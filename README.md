# sopho-poetry-tts

Chinese poetry TTS training pipeline: **FastSpeech2 distillation + MAS (Monotonic
Alignment Search) duration learning**, targeting on-device inference in the
[SuFei](https://github.com/WSQS/SuFei) poetry-reading Android app.

## What this is

A research training pipeline that produces a small (7.6M params, ~50 MB fp16)
FastSpeech2 + HiFi-GAN TTS model capable of reading classical Chinese poetry
offline on Android. The key innovation is **MAS-based duration learning**
(ADR-0009): phone-audio alignment is learned jointly during training, removing
the dependence on externally-provided duration labels and unlocking arbitrary
`(text, audio)` data sources (CosyVoice, real recordings) without MFA or teacher
reverse-engineering.

## Pipeline overview

```
poems (text)
  → G2P (pypinyin, 268-phoneme PaddleSpeech vocab)
  → teacher audio (CosyVoice3 / PaddleSpeech FS2)
  → mel / f0 / energy extraction
  → MAS automatic alignment (no external duration labels)
  → FastSpeech2 training
  → ONNX export + fp16 quantization
  → deploy artifact (50 MB) consumed by the SuFei app
```

## Repository layout

```
scripts/
├── mas.py, nar_train_align.py    # MAS alignment + training (active)
├── export_m3v6_onnx.py           # checkpoint → ONNX
├── fp16_m3v6_onnx.py             # fp16 quantization
├── package_m3v6_deploy.py        # deploy artifact packaging
├── eval_*.py                     # CER evaluation via FunASR
├── m3_*.py                       # CosyVoice data generation / feature prep
├── diag_*.py                     # diagnostics (e.g. 0027 repetition analysis)
└── archive/                      # historical / superseded scripts (reference only)
```

## Current status

**Latest model: m3v6** — holdout CER 21.0% (first to beat production v9's 21.5%
at zero external duration labels), reaching the CosyVoice direct-read floor
(~18–20%).

| metric        | m3v6 (fp16) | fp32 baseline | production v9 |
|---------------|-------------|---------------|---------------|
| train CER     | 20.3%       | 20.6%         | 24.0%         |
| holdout CER   | 21.9%       | 21.0%         | 21.5%         |

Deploy artifact: 50.3 MB (FS2 17.9 MB fp16 + HiFi-GAN 32.4 MB fp16).

## Relationship to SuFei

This repo was split out of the SuFei app repo (`tools/tts-training/`). The app
consumes the deploy artifacts; it does not depend on the training code. Model
weights and training data are hosted on HuggingFace (links TBD).

## Status

Active research. Not a stable product — scripts evolve with experiments.
