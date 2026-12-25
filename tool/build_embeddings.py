#!/usr/bin/env python3
"""Offline script to pre-compute int8-quantized embeddings for all 701 Gita shlokas.

Usage:
    pip install sentence-transformers numpy
    python3 tool/build_embeddings.py

Output:
    gita/embeddings.bin
"""

import argparse
import json
import struct
from pathlib import Path

import numpy as np
import torch
from sentence_transformers import SentenceTransformer

MAGIC = b"GITA"
VERSION = 1


def load_shloka_records(gita_dir: Path) -> list[tuple[int, int, str]]:
    chapters = json.loads((gita_dir / "chapters.json").read_text(encoding="utf-8"))
    shlokas_data = json.loads((gita_dir / "shlokas.json").read_text(encoding="utf-8"))
    commentary_data = json.loads(
        (gita_dir / "commentary.json").read_text(encoding="utf-8")
    )

    chapter_names = {
        c["chapter_number"]: c.get("translation") or c.get("name") or ""
        for c in chapters
    }
    commentary_by_ref: dict[tuple[int, int], dict] = {}
    for ch in commentary_data:
        cn = ch["chapter_number"]
        for v in ch["shlokas"]:
            commentary_by_ref[(cn, v["verse_number"])] = v

    records: list[tuple[int, int, str]] = []
    for ch in shlokas_data:
        cn = ch["chapter_number"]
        ch_name = chapter_names.get(cn, f"Chapter {cn}")
        for v in ch["shlokas"]:
            vn = v["verse_number"]
            comm = commentary_by_ref.get((cn, vn), {})
            text = " | ".join(
                part.strip()
                for part in (
                    f"BG {cn}.{vn} ({ch_name})",
                    v.get("shlok", ""),
                    v.get("transliteration", ""),
                    v.get("englishmeaning", ""),
                    comm.get("etsga", ""),
                    comm.get("htsrsd", ""),
                )
                if part and part.strip()
            )
            records.append((cn, vn, text))
    return records


def write_binary_index(
    out_path: Path,
    records: list[tuple[int, int, str]],
    embeddings: np.ndarray,
) -> None:
    count, dims = embeddings.shape
    with out_path.open("wb") as f:
        f.write(struct.pack("<4sHHH", MAGIC, VERSION, count, dims))
        for (cn, vn, _), vec in zip(records, embeddings):
            max_abs = float(np.max(np.abs(vec)))
            scale = max_abs / 127.0 if max_abs > 0 else 1.0
            quantized = np.clip(np.round(vec / scale), -127, 127).astype(np.int8)
            f.write(struct.pack("<BBf", cn, vn, scale))
            f.write(quantized.tobytes())


def main() -> None:
    parser = argparse.ArgumentParser(description="Build Gita vector index.")
    parser.add_argument(
        "--model",
        default="ibm-granite/granite-embedding-97m-multilingual-r2",
        help="HuggingFace SentenceTransformer model ID.",
    )
    parser.add_argument(
        "--gita-dir",
        type=Path,
        default=Path("gita"),
        help="Directory containing chapters.json, shlokas.json, commentary.json.",
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=Path("gita/embeddings.bin"),
        help="Output binary embeddings path.",
    )
    args = parser.parse_args()

    records = load_shloka_records(args.gita_dir)
    print(f"Loaded {len(records)} shlokas. Encoding with {args.model}...")

    model = SentenceTransformer(
        args.model,
        model_kwargs={"dtype": torch.float32},
    )
    texts = [r[2] for r in records]
    embeddings = model.encode(
        texts,
        normalize_embeddings=True,
        show_progress_bar=True,
        convert_to_numpy=True,
    ).astype(np.float32)

    write_binary_index(args.output, records, embeddings)
    size_kb = args.output.stat().st_size / 1024.0
    print(f"Wrote {args.output} ({size_kb:.1f} KB, dims={embeddings.shape[1]})")


if __name__ == "__main__":
    main()
