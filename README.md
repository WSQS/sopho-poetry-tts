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
PIPELINE.md              # ← start here: the 10-stage active pipeline
KNOWN_ISSUES.md
scripts/                 # 17 load-bearing scripts (import-closure verified)
data/                    # G2P + eval fixtures only (all training/eval data in the data repo)
docs/
├── NAR_INTERFACE_SPEC.md   # app-facing engine contract
└── history/                # experiment log (v3→v10, M1–M3) + phase specs
```

See [`PIPELINE.md`](PIPELINE.md) for the stage-by-stage script map. Superseded
experiments and one-off diagnostics are not kept in the tree — they live in git
history.

## Current status

**Latest model: m3v6.** The fp32 checkpoint reaches holdout CER 21.0% — the
first zero-external-duration model to beat production v9 (21.5%), approaching
the CosyVoice direct-read floor (~18–20%). The **shipped fp16** artifact is
20.3% train / 21.9% holdout: a clear win over v9 on train (24.0%), and within
noise of v9 on holdout.

| metric        | m3v6 (fp16) | fp32 baseline | production v9 |
|---------------|-------------|---------------|---------------|
| train CER     | 20.3%       | 20.6%         | 24.0%         |
| holdout CER   | 21.9%       | 21.0%         | 21.5%         |

Deploy artifact: 50.3 MB (FS2 17.9 MB fp16 + HiFi-GAN 32.4 MB fp16).

## Relationship to SuFei

This repo was split out of the SuFei app repo (`tools/tts-training/`). The app
consumes the deploy artifacts; it does not depend on the training code. Model
weights are hosted on HuggingFace (`Sopho/sopho-poetry-tts`, public, tag `v0.1`);
training data lives in a separate data repository (`Sopho/sopho-poetry-tts-data`,
HF Dataset, public, CC-BY-4.0, tag `v0.1`).

> **Active research** — not a stable product; scripts evolve with experiments.

## License

[MIT](LICENSE).
