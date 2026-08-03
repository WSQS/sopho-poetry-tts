# Known Issues

Current, open issues in this repo. Historical bug records — comma-encoding,
garbage MFA durations, copyparty / rtx-infra workarounds, all since fixed or
obsoleted by MAS duration learning — live in git history and
[`docs/history/PROGRESS.md`](docs/history/PROGRESS.md).

## 1. Bare clone cannot reproduce training without the data repo

Paths are no longer hardcoded: every data-reading script resolves the data/output
root from `SUFEI_TRAIN_ROOT` (default `E:/sufei-training`, the rtx layout);
`m3_gen_cosyvoice.py` uses `COSY_ROOT` and `m3_select_phase2.py` uses
`SUFEI_APP_ASSETS`. But the artifacts the scripts read — manifests, norm stats,
teacher/GT audio, feature `.npz`, checkpoints, ONNX weights — are untracked by
design and live under `SUFEI_TRAIN_ROOT`, not in this repo. The canonical
training manifests the scripts default to (`m3p2*`, `train_300_*_v3`,
`holdout_20_manifest_v3`) live in the data repository.

The committed `data/` is **code fixtures only**: the G2P polyphone table
(`polyphone_overrides.json`), the G2P unit-test cases (`g2p_test_cases.json`),
and the frozen content-eval set (`test_set_v1.json`).

**To reproduce:** clone the data repo (`Sopho/sopho-poetry-tts-data`) and point
`SUFEI_TRAIN_ROOT` at it (or at the rtx `E:/sufei-training` layout).

## 2. Shipped fp16 holdout marginally above v9

The fp16 artifact is 21.9% holdout CER vs production v9's 21.5% (the fp32
checkpoint is 21.0%). Within noise, but fp16 quantization gives back a little on
holdout. On-device the app ships **fp32** — fp16 FastSpeech2 collapses to a
0-frame mel on onnxruntime-android (ARM) CPU — so this only affects the fp16
artifact, not the deployed model.
