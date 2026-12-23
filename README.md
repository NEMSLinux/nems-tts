# nems-tts

Local neural text-to-speech (TTS) package for **NEMS Linux**. `nems-tts` bundles the [Piper](https://github.com/rhasspy/piper) neural TTS engine and high-fidelity US English voice models into a single package for `arm64`, `armhf`, and `amd64`-based NEMS Servers, integrated with `speech-dispatcher`, PulseAudio, and NEMS System Settings Tool (SST).

## Features

* **Offline Neural Speech:** Fast, local speech synthesis powered by Piper (`2023.11.14-2`) with zero cloud dependencies.
* **Dual High-Fidelity Voices:** Ships with natural US English female (`en_US-hfc_female-medium`) and male (`en_US-hfc_male-medium`) neural voice models, licensed under Public Domain.
* **Live Voice Switching:** Reads `tts_voice` from NEMS SST (`female`, `male`, or any `.onnx` model name in `/opt/piper/voices/`) on each utterance without requiring service or browser restarts.
* **nems-kiosk Ready:** Exposes voices through `speech-dispatcher` so NEMS Central Command Tactical Overview and other browser interfaces can use the Web Speech API (`window.speechSynthesis`) over HDMI when in Kiosk mode.
