#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEBPACK_DIR="${SCRIPT_DIR}/debpack"
PIPER_VER="2023.11.14-2"
HF_BASE="https://huggingface.co/rhasspy/piper-voices/resolve/v1.0.0/en/en_US"

declare -A ARCH_MAP=(
  ["arm64"]="aarch64"
  ["armhf"]="armv7l"
  ["amd64"]="x86_64"
)

rm -rf "${DEBPACK_DIR}/opt/piper/arch" "${DEBPACK_DIR}/opt/piper/voices"
mkdir -p "${DEBPACK_DIR}/opt/piper/arch" "${DEBPACK_DIR}/opt/piper/voices"

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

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

# Stage compatible v1.0.0 female (lessac) and male (ryan) neural voice models
VOICES=(
  "lessac/medium/en_US-lessac-medium"
  "ryan/medium/en_US-ryan-medium"
)

for voice_path in "${VOICES[@]}"; do
  model_name="$(basename "$voice_path")"
  onnx_file="${DEBPACK_DIR}/opt/piper/voices/${model_name}.onnx"
  json_file="${DEBPACK_DIR}/opt/piper/voices/${model_name}.onnx.json"

  echo "Fetching voice model: ${model_name}..."
  curl -fL "${HF_BASE}/${voice_path}.onnx" -o "$onnx_file"
  curl -fL "${HF_BASE}/${voice_path}.onnx.json" -o "$json_file"

  # Verify model downloaded cleanly (must be > 1 MB)
  if [ "$(stat -c%s "$onnx_file")" -lt 1000000 ]; then
    echo "Error: Downloaded model ${onnx_file} is unexpectedly small." >&2
    exit 1
  fi
done

# Enforce Debian package permissions
chmod 755 "${DEBPACK_DIR}/DEBIAN/postinst" "${DEBPACK_DIR}/DEBIAN/prerm" "${DEBPACK_DIR}/usr/local/bin/nems-tts"
chmod 644 "${DEBPACK_DIR}/DEBIAN/control" "${DEBPACK_DIR}/etc/speech-dispatcher/modules/piper.conf"

PKG_VER=$(awk '/^Version:/ {print $2}' "${DEBPACK_DIR}/DEBIAN/control")
OUT_DEB="${SCRIPT_DIR}/nems-tts_${PKG_VER}_all.deb"

dpkg-deb --root-owner-group --build "$DEBPACK_DIR" "$OUT_DEB"
echo "Built: ${OUT_DEB}"
