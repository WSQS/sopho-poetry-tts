# Data Repository Spec — `sopho-poetry-tts-data`

The training data for this pipeline lives in a **separate HuggingFace Dataset**,
not in this code repo (which tracks only scripts + a few small fixtures). This
spec defines its layout so the two stay coherent.

- **Host:** HuggingFace Dataset `<user>/sopho-poetry-tts-data`
- **Visibility:** public
- **License:** CC-BY-4.0 (poems are public-domain; features/audio are derived —
  attribution requested). Teacher-audio provenance is documented per lineage.
- **Versioning:** semantic **git tags**, never in filenames. First tag `v0.1`
  snapshots the whole repo (both lineages). Filenames stay stable across
  versions; bump the tag when data changes (`v0.2` add poems, `v1.0` breaking).

## Two lineages (by teacher source, both active)

The repo holds two **co-equal** datasets, one per teacher model. Neither is
"legacy": the FS2 set is the provenance of production **v9** and stays reusable
(retraining v9, or CosyVoice-vs-FS2 teacher comparisons).

| Lineage dir | Teacher | Trained | Provenance / license |
|-------------|---------|---------|----------------------|
| `cosyvoice3/` | Fun-CosyVoice3-0.5B | m3_v6 (current) | CosyVoice3, Apache-2.0 |
| `paddlespeech_fs2/` | PaddleSpeech FS2 (CSMSC) | v9 (production) | PaddleSpeech, Apache-2.0 |

Apache-2.0 imposes no restriction on model outputs, so redistributing the
generated teacher audio is permitted.

## Layout

```
sopho-poetry-tts-data/              (HF Dataset · public · CC-BY-4.0 · tag v0.1)
├── README.md                       # dataset card: lineages, schema, provenance
├── poems.jsonl                     # shared source text, keyed by poem_id
│                                   #   {poem_id, title, dynasty, author, content}
├── cosyvoice3/
│   ├── manifests/
│   │   ├── train.jsonl
│   │   ├── holdout.jsonl
│   │   └── external_unseen.jsonl
│   ├── norm_stats.json             # mel/f0/energy mean+std over train
│   ├── features/  poem_XXXX.npz    # LFS · mel[T,80]+f0+energy · ~355 MB / 1023
│   └── audio/     poem_XXXX.wav    # LFS · teacher, 24 kHz · ~980 MB
└── paddlespeech_fs2/
    ├── manifests/ {train,holdout}.jsonl
    ├── norm_stats.json
    ├── features/  poem_XXXX.npz    # LFS · ~84 MB / 320
    └── audio/     poem_XXXX.wav    # LFS · ~78 MB (from paddle_mfa_corpus)
```

`poems.jsonl` is shared iff the poem_id scheme is consistent across lineages
(verified at build; otherwise it moves into each lineage dir).

## Manifest schema (cleaned for v0.1)

```
poem_id       str    # keys into poems.jsonl, features/, audio/
phoneme_ids   [int]  # 268-phone PaddleSpeech vocab
durations     [int]  # per-phone frames (FS2 lineage: MFA; CosyVoice: MAS-cached, may be absent)
feat_path     str    # repo-relative, e.g. "cosyvoice3/features/poem_0309.npz"  (was mel_path)
audio_path    str    # repo-relative, e.g. "cosyvoice3/audio/poem_0309.wav"     (new)
n_frames      int    # mel frame count (was mel_len)
n_phonemes    int
text          str
asr_cer       float  # FunASR CER gate
```

Renames from the rtx manifests: `mel_path → feat_path`, `mel_len → n_frames`,
plus paths rewritten repo-relative. The training code is updated to match (same
pass as the `SUFEI_TRAIN_ROOT` change below).

## How the code repo consumes it (coherence fix)

Pipeline scripts drop their hardcoded `E:/sufei-training` root and read
`SUFEI_TRAIN_ROOT` (default = repo root). On any machine: check out / `hf
download` the data repo, point `SUFEI_TRAIN_ROOT` at it → scripts read the
committed manifests, which reference features/audio that exist. This closes the
current gap where scripts read rtx-only manifests (`m3p2*`, `m3b*`, `_v3`) that
were never in the repo. See `KNOWN_ISSUES.md` #1–#2.

## Build plan

1. **Assemble on rtx** (no HF login needed): for each lineage, take the poem_ids
   in its manifests (train ∪ holdout ∪ external), copy the matching `.npz` /
   `.wav` from the rtx dirs into `features/` / `audio/` keyed by poem_id, rewrite
   manifest paths repo-relative, apply field renames, drop rejected poems.
   - cosyvoice3 features: `m3p2_features/`; audio: `m3_cosyvoice_phase1+2/`
   - fs2 features: `paddle_distill_features_v3/`; audio: `paddle_mfa_corpus/`
2. **Push** on `huggingface-cli login`: create the dataset repo, upload, tag `v0.1`.
3. **Wire the code repo** to `SUFEI_TRAIN_ROOT` + field renames (closes the path
   hardcoding + coherence issues).
