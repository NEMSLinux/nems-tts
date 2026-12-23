# nems-tts

Local neural text-to-speech (TTS) package for **NEMS Linux**. `nems-tts` bundles the [Piper](https://github.com/rhasspy/piper) neural TTS engine and high-fidelity US English voice models into a single package for `arm64`, `armhf`, and `amd64`-based NEMS Servers, integrated with `speech-dispatcher`, PulseAudio, and NEMS System Settings Tool (SST).

## Features

* **Offline Neural Speech:** Fast, local speech synthesis powered by Piper (`2023.11.14-2`) with zero cloud dependencies.
* **Dual High-Fidelity Voices:** Ships with `int8`-quantized US English female (`en_US-hfc_female-medium`) and male (`en_US-hfc_male-medium`) neural voice models.
* **Live Voice Switching:** Reads `tts_voice` from NEMS SST (`female`, `male`, or any `.onnx` model name in `/opt/piper/voices/`) on each utterance without requiring service or browser restarts.
* **nems-kiosk Ready:** Exposes voices through `speech-dispatcher` so NEMS Central Command Tactical Overview and other browser interfaces can use the Web Speech API (`window.speechSynthesis`) over HDMI when in Kiosk mode.

## Usage & Configuration

### Selecting a Voice (NEMS System Settings Tool)

Set `HDMI Voice` on the TV Dashboard tab.

Supported values:

* `Female` — Uses `en_US-lessac-medium`
* `Male` — Uses `en_US-joe-medium` (Default)
* `<model_name>` — Any compatible `.onnx` filename placed in `/opt/piper/voices/`

### Command-Line Testing

```bash
# Speak using the active voice in nems.conf
nems-tts "NEMS Linux neural text to speech is online."

# List all installed voice models (used by NEMS SST)
nems-tts --list-voices

# Test via speech-dispatcher
spd-say "Testing speech dispatcher integration."

```

## Licensing & Attribution

### NEMS TTS Scripts & Packaging

* **License:** GNU General Public License v3.0 (GPL-3.0)
* **Copyright:** NEMS Linux / Robbie Ferguson

### Piper TTS Engine

* **Component:** `/opt/piper/current/piper` (`rhasspy/piper` v2023.11.14-2)
* **License:** [MIT License](https://github.com/rhasspy/piper/blob/master/LICENSE.md) — Copyright (c) 2022 Michael Hansen
* **Note:** Piper incorporates phonemization support derived from `espeak-ng`, which is licensed under the [GNU General Public License v3.0 (GPL-3.0)](https://github.com/rhasspy/espeak-ng).

### Voice Models (`en_US-hfc_female-medium` & `en_US-hfc_male-medium` `v1.0.0`)

* **Files:** `/opt/piper/voices/en_US-hfc_female-medium.onnx` and `/opt/piper/voices/en_US-hfc_male-medium.onnx`
* **License:** [Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0)](https://creativecommons.org/licenses/by-nc-sa/4.0/)
* **Attribution:** Fine-tuned by Michael Hansen ([Rhasspy / piper-voices `v1.0.0`](https://huggingface.co/rhasspy/piper-voices/tree/v1.0.0)) from the **Hi-Fi Captain** speech corpus published by the **National Institute of Information and Communications Technology (NICT)** ([https://ast-astrec.nict.go.jp/en/release/hi-fi-captain/](https://ast-astrec.nict.go.jp/en/release/hi-fi-captain/)).
