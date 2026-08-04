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

**Schema mismatch (data repo is not drop-in).** The published data-repo
manifests are re-assembled: each record uses `n_frames` (the training
`Dataset` reads `mel_len`) and carries no `text` (the ONNX export CER reads
`text`). Features (`<lineage>/features/<poem_id>.npz`) and norm stats
(`<lineage>/norm_stats.json`) *are* drop-in — pass them via `--feature_dir` /
`--stats`. Only the manifest needs rewriting.

**To reproduce from the data repo:** clone `Sopho/sopho-poetry-tts-data`, then
convert a manifest with `scripts/adapt_datarepo_manifest.py` (renames
`n_frames -> mel_len`, backfills `text` from `poems.jsonl`):

    python scripts/adapt_datarepo_manifest.py --data-repo <checkout> \
        --lineage paddlespeech_fs2 --split train --out train_adapted.jsonl
    python scripts/nar_train_align.py --manifest train_adapted.jsonl \
        --feature_dir <checkout>/paddlespeech_fs2/features \
        --stats <checkout>/paddlespeech_fs2/norm_stats.json

Alternatively point `SUFEI_TRAIN_ROOT` at the rtx `E:/sufei-training` layout,
whose manifests already use the training schema.

## 2. Shipped fp16 holdout marginally above v9

The fp16 artifact is 21.9% holdout CER vs production v9's 21.5% (the fp32
checkpoint is 21.0%). Within noise, but fp16 quantization gives back a little on
holdout. On-device the app ships **fp32** — fp16 FastSpeech2 collapses to a
0-frame mel on onnxruntime-android (ARM) CPU — so this only affects the fp16
artifact, not the deployed model.
