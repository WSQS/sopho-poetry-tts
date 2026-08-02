# Known Issues

Current, open issues in this repo. Historical bug records — comma-encoding,
garbage MFA durations, copyparty / rtx-infra workarounds, all since fixed or
obsoleted by MAS duration learning — live in git history and
[`docs/history/PROGRESS.md`](docs/history/PROGRESS.md).

## 1. Scripts hardcode machine-specific paths — a bare clone can't run

Several scripts assume the training machine's layout instead of resolving paths
relative to the repo:

| Script | Hardcoded path |
|--------|----------------|
| `export_m3v6_onnx`, `fp16_m3v6_onnx`, `m3_prep_features`, `m3_phase0_assess`, `eval_mas_alignment`, `package_m3v6_deploy` | `E:/sufei-training` (rtx) |
| `phone_coverage_audit` | `C:\Users\...\SuFei\tools\tts-training` — **dead pre-split path** |
| `m3_select_phase2` | absolute write into the SuFei app's `assets/` |
| `m3_gen_cosyvoice` | `/home/sophomore/CosyVoice` + venv shebang (rtx WSL) |

The other 8 scripts use portable `Path(__file__).resolve().parents[1]`.

**Fix:** centralize on one env-configurable root (e.g. `SUFEI_TRAIN_ROOT`,
default = repo root), done together with the data-repo split so the root can
point at wherever the data lives. Deferred until the data repo lands.

## 2. Bare clone cannot reproduce training

Heavy artifacts (teacher/GT audio, feature `.npz`, checkpoints, ONNX weights)
are untracked by design. The committed `data/` manifests are also a curated
subset whose names don't match what the pipeline scripts actually read
(`m3p2*`, `m3b*`, `train_300_*_v3`, which live on rtx). **Fix:** move training
data to a dedicated data repository (planned); `data/` here then shrinks to
code fixtures only.

## 3. Shipped fp16 holdout marginally above v9

The fp16 artifact is 21.9% holdout CER vs production v9's 21.5% (the fp32
checkpoint is 21.0%). Within noise, but fp16 quantization gives back a little on
holdout. Monitor whether it matters on-device.
