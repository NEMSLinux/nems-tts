# nems-tts

Local neural text-to-speech (TTS) package for **NEMS Linux**. `nems-tts` bundles the [Piper](https://github.com/rhasspy/piper) neural TTS engine and high-fidelity US English voice models into a single package for `arm64`, `armhf`, and `amd64`-based NEMS Servers, integrated with `speech-dispatcher`, PulseAudio, and NEMS System Settings Tool (SST).

## Features

* **Offline Neural Speech:** Fast, local speech synthesis powered by Piper (`2023.11.14-2`) with zero cloud dependencies.
* **Dual US English Voices:** Ships with natural US English female (`en_US-lessac-medium`) and male (`en_US-ryan-medium`) neural voice models.
* **Live Voice Switching:** Reads `tts_voice` from NEMS SST (`female`, `male`, or any `.onnx` model name in `/opt/piper/voices/`) on each utterance without requiring service or browser restarts.
* **nems-kiosk Ready:** Exposes voices through `speech-dispatcher` so NEMS Central Command Tactical Overview and other browser interfaces can use the Web Speech API (`window.speechSynthesis`) over HDMI when in Kiosk mode.

## Usage & Configuration

### Selecting a Voice (NEMS System Settings Tool)

Set `HDMI Voice` on the TV Dashboard tab.

Supported values:

* `Female` — Uses `en_US-lessac-medium`
* `Male` — Uses `en_US-ryan-medium`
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

### Voice Models (`en_US-lessac-medium` & `en_US-ryan-medium`)

* **Source:** [Rhasspy / piper-voices (`v1.0.0`)](https://huggingface.co/rhasspy/piper-voices/tree/v1.0.0) (Repository distributed under the [MIT License](https://www.google.com/search?q=https://huggingface.co/rhasspy/piper-voices/blob/v1.0.0/LICENSE))
* **`en_US-ryan-medium`:** Trained from speech recordings contributed by Ryan for Rhasspy/Piper (MIT).
* **`en_US-lessac-medium`:** Trained from the Lessac Technologies dataset (Blizzard Challenge 2013); refer to the upstream `MODEL_CARD` in `rhasspy/piper-voices` for dataset attribution details.
