"""Adapt a published data-repo manifest to the training schema.

The public data repository (``Sopho/sopho-poetry-tts-data``) stores each
manifest record as::

    {"poem_id", "phoneme_ids", "durations", "feat_path", "audio_path",
     "n_frames", "n_phonemes", "asr_cer"}

but the training ``Dataset`` (``nar_train.TTSDataset``) reads ``mel_len`` and the
ONNX export CER (``export_m3v6_onnx.py``) reads ``text`` — neither of which the
data-repo manifest carries. This script rewrites a data-repo manifest into the
training schema, renaming ``n_frames -> mel_len`` and backfilling ``text`` from
the repo's ``poems.jsonl`` (which is keyed by ``poem_id`` for both lineages).

Features and normalization stats need no rewrite — pass them straight through:

    --feature_dir <data-repo>/<lineage>/features
    --stats       <data-repo>/<lineage>/norm_stats.json

Usage::

    python scripts/adapt_datarepo_manifest.py \
        --data-repo /path/to/sopho-poetry-tts-data \
        --lineage paddlespeech_fs2 --split train \
        --out /path/to/train_adapted.jsonl
"""
import argparse
import json
from pathlib import Path


def load_poem_texts(poems_path: Path) -> dict:
    texts = {}
    with open(poems_path, encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            r = json.loads(line)
            texts[r["poem_id"]] = r["text"]
    return texts


def adapt(data_repo: Path, lineage: str, split: str, out_path: Path) -> None:
    src = data_repo / lineage / "manifests" / f"{split}.jsonl"
    if not src.is_file():
        raise SystemExit(f"manifest not found: {src}")
    poems = load_poem_texts(data_repo / "poems.jsonl")

    out_path.parent.mkdir(parents=True, exist_ok=True)
    n = 0
    missing_text = 0
    with open(src, encoding="utf-8") as fin, open(out_path, "w", encoding="utf-8") as fout:
        for line in fin:
            line = line.strip()
            if not line:
                continue
            r = json.loads(line)
            pid = r["poem_id"]
            text = poems.get(pid)
            if text is None:
                missing_text += 1
            rec = {
                "poem_id": pid,
                "text": text or "",
                "phoneme_ids": r["phoneme_ids"],
                "durations": r["durations"],
                "mel_len": r["n_frames"],  # data-repo schema -> training schema
            }
            fout.write(json.dumps(rec, ensure_ascii=False) + "\n")
            n += 1

    print(f"Adapted {n} records: {src} -> {out_path}")
    if missing_text:
        print(f"[warn] {missing_text}/{n} records had no text in poems.jsonl")
    print(f"feature_dir: {data_repo / lineage / 'features'}")
    print(f"stats:       {data_repo / lineage / 'norm_stats.json'}")


if __name__ == "__main__":
    p = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    p.add_argument("--data-repo", required=True,
                   help="path to a sopho-poetry-tts-data checkout")
    p.add_argument("--lineage", required=True,
                   choices=["cosyvoice3", "paddlespeech_fs2"])
    p.add_argument("--split", default="train",
                   help="manifest split: train | holdout | external_unseen")
    p.add_argument("--out", required=True,
                   help="output manifest path (training schema)")
    args = p.parse_args()
    adapt(Path(args.data_repo), args.lineage, args.split, Path(args.out))
