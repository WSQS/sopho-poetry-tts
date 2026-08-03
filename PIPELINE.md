# Pipeline

The **active** training pipeline that produces the shipped 50 MB fp16 model
(m3_v6, FastSpeech2 + HiFi-GAN, MAS duration learning). Every script listed
here is load-bearing — verified by import closure. Superseded experiments
(v3–v10, teacher-duration lineage, one-off diagnostics) live in git history and
`docs/history/`.

## Stages

| # | Stage | Script | Notes |
|---|-------|--------|-------|
| 1 | Poem selection + training-text build | `m3_select_phase2.py` | filters + `build_text` = `{title}，{dynasty}{author}。{content}` |
| 2 | Teacher audio (CosyVoice3) | `m3_gen_cosyvoice.py` | teacher wavs for distillation |
| 3 | G2P → phonemes | `generate_paddlespeech_distillation_data.py` | `text_to_phonemes`, 268-phone PaddleSpeech vocab (shared lib) |
| 4 | Dot-token fix | `m3_fix_dot_token.py` | `·` (朝代·作者) emits **no** token — repetition-bug fix |
| 5 | Feature extraction (mel/f0/energy) | `m3_prep_features.py` | uses `m3_phase0_assess.extract_mel` (HiFiGAN-matched mel convention) + norm stats |
| 6 | MAS alignment | `mas.py` | monotonic phone↔audio alignment; **no external duration labels** (ADR-0009) |
| 7 | FastSpeech2 training | `nar_train_align.py` | model `nar_fastspeech2.py`; shared utils in `nar_train.py`; uses `mas.py` |
| 8 | ONNX export + parity | `export_m3v6_onnx.py` | fastspeech2_sufei.onnx, PyTorch↔ONNX CER parity |
| 9 | fp16 quantization | `fp16_m3v6_onnx.py` | seq/norm ops kept fp32; I/O fp32 (keep_io_types) → 50 MB |
| 10 | Deploy packaging | `package_m3v6_deploy.py` | app-named files + `SHA256SUMS.txt` + `manifest.json` |

## Evaluation & audit

| Script | Purpose |
|--------|---------|
| `eval_unified.py` | 4-path CER (teacher / vocoder-recon / student-denorm / denorm-bug); exposes `cer_detail` |
| `eval_tts.py` | content-correctness lib (early-stop, missing/repeated lines, CER); imported by most evals |
| `eval_mas_alignment.py` | MAS alignment quality vs teacher durations |
| `phone_coverage_audit.py` | unseen-poem phone/bigram/trigram coverage vs training set |

## Import closure (why these 17)

Two scripts look removable but are **not**:
- `nar_train.py` — imported by `nar_train_align.py` for shared training utils.
- `m3_phase0_assess.py` — imported by `m3_prep_features.py` for `extract_mel` / `SR`.

`eval_tts.py` and `eval_unified.py` are libraries (ASR/CER helpers), imported by
the export/quantization/eval scripts, not standalone one-offs.

## Data

`data/` holds **code fixtures only**: the G2P polyphone table
(`polyphone_overrides.json`), G2P unit-test cases (`g2p_test_cases.json`), and
the frozen content-eval set (`test_set_v1.json`). All training data — manifests,
norm stats, feature `.npz`, teacher/GT audio, checkpoints, ONNX weights — lives
under `SUFEI_TRAIN_ROOT` (rtx, or a checkout of the data repo), untracked here.

> Note: every data-reading script resolves paths from `SUFEI_TRAIN_ROOT`
> (default `E:/sufei-training`, the rtx layout). The canonical training manifests
> (`m3p2*`, `*_v3`) live in the data repo (`Sopho/sopho-poetry-tts-data`); a bare
> clone reproduces training only after pointing `SUFEI_TRAIN_ROOT` at a checkout
> of it. See `KNOWN_ISSUES.md`.

## History

Full experiment log (v3→v10, M1–M3 phases, deployment decisions) and the phase
specs are in [`docs/history/`](docs/history/). The app-facing engine contract is
[`docs/NAR_INTERFACE_SPEC.md`](docs/NAR_INTERFACE_SPEC.md).
