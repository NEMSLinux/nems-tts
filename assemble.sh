#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEBPACK_DIR="${SCRIPT_DIR}/debpack"
QUANTIZER="${SCRIPT_DIR}/scripts/quantize_onnx.py"
PIPER_VER="2023.11.14-2"
HF_BASE="https://huggingface.co/rhasspy/piper-voices/resolve/v1.0.0/en/en_US"

TMP_DIR=$(mktemp -d)
trap 'rm -rf -- "$TMP_DIR"' EXIT

declare -A ARCH_MAP=(
  ["arm64"]="aarch64"
  ["armhf"]="armv7l"
  ["amd64"]="x86_64"
)

# Use system Python if quantization libraries exist, otherwise build a temporary venv inside TMP_DIR
if python3 -c "import onnx_graphsurgeon, onnx, numpy, onnxruntime" 2>/dev/null; then
  PYTHON_BIN="python3"
else
  VENV_DIR="${TMP_DIR}/venv"
  echo "Creating temporary Python environment for ONNX quantization..."
  python3 -m venv "$VENV_DIR"
  "${VENV_DIR}/bin/pip" install --upgrade pip >/dev/null
  "${VENV_DIR}/bin/pip" install numpy onnx onnx-graphsurgeon onnxruntime >/dev/null
  PYTHON_BIN="${VENV_DIR}/bin/python3"
fi

rm -rf "${DEBPACK_DIR}/opt/piper/arch" "${DEBPACK_DIR}/opt/piper/voices"
mkdir -p "${DEBPACK_DIR}/opt/piper/arch" "${DEBPACK_DIR}/opt/piper/voices"

# Stage Piper runtime for each Debian architecture
for deb_arch in "${!ARCH_MAP[@]}"; do
  piper_arch="${ARCH_MAP[$deb_arch]}"
  tarball="${TMP_DIR}/piper_${piper_arch}.tar.gz"
  url="https://github.com/rhasspy/piper/releases/download/${PIPER_VER}/piper_linux_${piper_arch}.tar.gz"

  echo "Fetching Piper (${deb_arch} / ${piper_arch})..."
  curl -fL "$url" -o "$tarball"
  mkdir -p "${TMP_DIR}/extract_${deb_arch}"
  tar -xzf "$tarball" -C "${TMP_DIR}/extract_${deb_arch}"
  mv "${TMP_DIR}/extract_${deb_arch}/piper" "${DEBPACK_DIR}/opt/piper/arch/${deb_arch}"
  chmod 755 "${DEBPACK_DIR}/opt/piper/arch/${deb_arch}/piper"
done

# Stage and quantize compatible v1.0.0 Hi-Fi Captain female and male voice models
VOICES=(
  "hfc_female/medium/en_US-hfc_female-medium"
  "hfc_male/medium/en_US-hfc_male-medium"
)

HOST_ARCH=$(dpkg --print-architecture)
HOST_PIPER="${DEBPACK_DIR}/opt/piper/arch/${HOST_ARCH}/piper"

for voice_path in "${VOICES[@]}"; do
  model_name="$(basename "$voice_path")"
  raw_onnx="${TMP_DIR}/${model_name}.onnx"
  out_onnx="${DEBPACK_DIR}/opt/piper/voices/${model_name}.onnx"
  out_json="${DEBPACK_DIR}/opt/piper/voices/${model_name}.onnx.json"

  echo "Fetching voice model: ${model_name}..."
  curl -fL "${HF_BASE}/${voice_path}.onnx" -o "$raw_onnx"
  curl -fL "${HF_BASE}/${voice_path}.onnx.json" -o "$out_json"

  echo "Quantizing ${model_name} (int8 per-channel weights)..."
  "$PYTHON_BIN" "$QUANTIZER" \
    --method integer_weights \
    --per-channel \
    --ir-version 8 \
    --output_dir "${DEBPACK_DIR}/opt/piper/voices" \
    --output_suffix ".onnx" \
    --verbose \
    "$raw_onnx"

  # Verify quantized model size (> 5 MB)
  if [ "$(stat -c%s "$out_onnx")" -lt 5000000 ]; then
    echo "Error: Quantized model ${out_onnx} is unexpectedly small." >&2
    exit 1
  fi

  # Smoke-test quantized model with the staged Piper runtime if running on a supported arch
  if [ -x "$HOST_PIPER" ]; then
    echo "Build verification test." | "$HOST_PIPER" --model "$out_onnx" --output_raw >/dev/null
  fi
done

# Enforce Debian package permissions
chmod 755 "${DEBPACK_DIR}/DEBIAN/postinst" "${DEBPACK_DIR}/DEBIAN/prerm" "${DEBPACK_DIR}/usr/local/bin/nems-tts"
[ -f "${DEBPACK_DIR}/DEBIAN/postrm" ] && chmod 755 "${DEBPACK_DIR}/DEBIAN/postrm"
chmod 644 "${DEBPACK_DIR}/DEBIAN/control" "${DEBPACK_DIR}/etc/speech-dispatcher/modules/piper.conf"

echo "Ready for ./build"
