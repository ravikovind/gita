#!/usr/bin/env python3
"""Encode cleaned multi-chunk JSONL into a compact self-contained GITA v2 binary.

Format (GITA v2, little-endian):
  0..3          magic b"GITA"
  4..5          uint16 version = 2
  6..9          uint32 count
  10..11        uint16 dims
  12..15        uint32 meta_len (UTF-8 bytes of compact JSON metadata)
  16..16+m      compact JSON with string lookup tables + per-chunk tuples:
                  [chunk_id, type_idx, chapter, verses, src_idx, author_idx, trad_idx, lang_idx]
  16+m..EOF     count records of:
                  float32 scale  (max_abs / 127.0)
                  int8[dims]     quantized L2-normalized vector

Usage:
  .venv/bin/python tool/build_embeddings_v2.py \
      --input scaling/clean_chunks.jsonl \
      --output scaling/embeddings_v2.bin \
      --eval
"""

from __future__ import annotations

import argparse
import json
import struct
from pathlib import Path

import numpy as np
import torch
from sentence_transformers import SentenceTransformer

MAGIC = b"GITA"
VERSION = 2

CH1_EVAL_QUERIES: list[tuple[str, str]] = [
    ("Where is the battlefield where both armies gather?", "en"),
    ("Why is Arjuna crying and refusing to fight?", "en"),
    ("Who is Sanjaya and how does he see the war?", "en"),
    ("What does Sri Ramanujacharya say about the opening of chapter 1?", "en"),
    ("अर्जुन का मन विचलित और दुखी क्यों हुआ?", "hi"),
    ("धृतराष्ट्र ने संजय से क्या पूछा?", "hi"),
    ("Arjuna ko yuddh me kyun dar lag raha tha?", "hinglish"),
]


def load_chunks(jsonl_path: Path) -> list[dict]:
    rows: list[dict] = []
    with jsonl_path.open("r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if line:
                rows.append(json.loads(line))
    return rows


def intern_table(values: list[str | None]) -> tuple[list[str], list[int]]:
    table: list[str] = []
    index: dict[str, int] = {}
    ids: list[int] = []
    for v in values:
        key = v or ""
        if key not in index:
            index[key] = len(table)
            table.append(key)
        ids.append(index[key])
    return table, ids


def write_v2_binary(
    out_path: Path,
    chunks: list[dict],
    embeddings: np.ndarray,
    model_id: str,
) -> tuple[int, int]:
    count, dims = embeddings.shape
    types, type_ids = intern_table([c.get("chunk_type") for c in chunks])
    sources, src_ids = intern_table([c.get("source_key") for c in chunks])
    authors, author_ids = intern_table([c.get("author") for c in chunks])
    translators, trans_ids = intern_table([c.get("translator") for c in chunks])
    traditions, trad_ids = intern_table([c.get("tradition") for c in chunks])
    langs, lang_ids = intern_table([c.get("lang") for c in chunks])

    items = [
        [
            c["chunk_id"],
            type_ids[i],
            int(c["chapter"]),
            c.get("verses", []),
            src_ids[i],
            author_ids[i],
            trans_ids[i],
            trad_ids[i],
            lang_ids[i],
        ]
        for i, c in enumerate(chunks)
    ]
    meta_obj = {
        "model": model_id,
        "dims": int(dims),
        "types": types,
        "sources": sources,
        "authors": authors,
        "translators": translators,
        "traditions": traditions,
        "langs": langs,
        "items": items,
    }
    meta_bytes = json.dumps(meta_obj, ensure_ascii=False, separators=(",", ":")).encode("utf-8")

    out_path.parent.mkdir(parents=True, exist_ok=True)
    with out_path.open("wb") as f:
        f.write(struct.pack("<4sHIHI", MAGIC, VERSION, count, dims, len(meta_bytes)))
        f.write(meta_bytes)
        for vec in embeddings:
            max_abs = float(np.max(np.abs(vec)))
            scale = max_abs / 127.0 if max_abs > 0 else 1.0
            quantized = np.clip(np.round(vec / scale), -127, 127).astype(np.int8)
            f.write(struct.pack("<f", scale))
            f.write(quantized.tobytes())

    return len(meta_bytes), count * (4 + dims)


AUTHOR_FILTER_HINTS: list[tuple[str, str]] = [
    ("ramanuja", "Sri Ramanujacharya"),
    ("shankar", "Adi Shankaracharya"),
    ("sivananda", "Swami Sivananda Ji"),
    ("ramsukhdas", "Swami Ramsukhdas Ji"),
    ("chinmayananda", "Swami Chinmayananda Ji"),
    ("chakravar", "Sri Vishvanatha Chakravarti Thakur"),
    ("prabhupada", "Srila Prabhupada"),
]


def strip_chunk_header(chunk: dict) -> str:
    """Removes repetitive `BG X.Y (Chapter) — Author:` prefix before embedding."""
    text = chunk["text"]
    if chunk.get("chunk_type") == "commentary":
        parts = text.split("\n", 1)
        return parts[1].strip() if len(parts) == 2 else text
    if chunk.get("chunk_type") in ("verse_en", "verse_hi"):
        parts = text.split("\n", 1)
        return parts[1].strip() if len(parts) == 2 else text
    return text


def detect_author_filter(query: str) -> str | None:
    low = query.lower()
    for needle, author in AUTHOR_FILTER_HINTS:
        if needle in low:
            return author
    return None


def read_v2_and_eval(
    bin_path: Path,
    chunks: list[dict],
    model: SentenceTransformer,
    queries: list[tuple[str, str]],
    mrl_dims: int | None = None,
    top_k: int = 5,
    use_author_filter: bool = True,
) -> None:
    raw = bin_path.read_bytes()
    magic, version, count, dims, meta_len = struct.unpack_from("<4sHIHI", raw, 0)
    assert magic == MAGIC and version == VERSION, f"Bad header: {magic} v{version}"
    meta = json.loads(raw[16 : 16 + meta_len].decode("utf-8"))
    offset = 16 + meta_len
    stride = 4 + dims
    scales = np.empty(count, dtype=np.float32)
    vecs = np.empty((count, dims), dtype=np.int8)
    for i in range(count):
        pos = offset + i * stride
        scales[i] = struct.unpack_from("<f", raw, pos)[0]
        vecs[i] = np.frombuffer(raw, dtype=np.int8, count=dims, offset=pos + 4)

    # Dequantize for exact runtime scoring simulation.
    mat = vecs.astype(np.float32) * scales[:, None]
    text_by_id = {c["chunk_id"]: c["text"] for c in chunks}

    print(f"\n=== Eval on {bin_path.name} ({count} chunks, {dims}d int8) ===")
    for q, qtype in queries:
        qvec = model.encode([q], normalize_embeddings=True, convert_to_numpy=True).astype(np.float32)[0]
        if mrl_dims and mrl_dims < qvec.shape[0]:
            qvec = qvec[:mrl_dims]
            qvec = qvec / (np.linalg.norm(qvec) + 1e-12)
        scores = mat @ qvec
        author_filter = detect_author_filter(q) if use_author_filter else None
        if author_filter:
            mask = np.array([author_filter in meta["authors"][it[5]] for it in meta["items"]])
            if mask.any():
                scores = np.where(mask, scores, -2.0)
        top_idx = np.argsort(-scores)[:top_k]
        tag = f" [filter={author_filter}]" if author_filter else ""
        print(f"\n[{qtype}]{tag} Q: {q}")
        for rank, idx in enumerate(top_idx, 1):
            it = meta["items"][idx]
            cid = it[0]
            ctype = meta["types"][it[1]]
            author = meta["authors"][it[5]]
            snippet = text_by_id.get(cid, "").replace("\n", " ")[:120]
            print(f"  {rank}. {scores[idx]:.3f}  {cid:26s} ({ctype} | {author}) :: {snippet}...")


def truncate_mrl(embeddings: np.ndarray, dims: int) -> np.ndarray:
    truncated = embeddings[:, :dims].astype(np.float32)
    norms = np.linalg.norm(truncated, axis=1, keepdims=True)
    norms = np.where(norms > 0, norms, 1.0)
    return truncated / norms


def main() -> None:
    parser = argparse.ArgumentParser(description="Build GITA v2 embeddings binary.")
    parser.add_argument("--input", type=Path, default=Path("scaling/clean_chunks.jsonl"))
    parser.add_argument("--output", type=Path, default=Path("scaling/embeddings_v2.bin"))
    parser.add_argument(
        "--model",
        default="ibm-granite/granite-embedding-97m-multilingual-r2",
        help="SentenceTransformer model ID (cached locally or HF).",
    )
    parser.add_argument("--mrl-dims", type=int, default=None, help="Optional MRL truncation dimension.")
    parser.add_argument("--batch-size", type=int, default=64)
    parser.add_argument("--local-files-only", action="store_true", help="Do not touch network.")
    parser.add_argument("--body-only", action="store_true", help="Strip repetitive header line before embedding.")
    parser.add_argument("--eval", action="store_true", help="Run Chapter 1 sanity eval after writing.")
    args = parser.parse_args()

    chunks = load_chunks(args.input)
    texts = [strip_chunk_header(c) for c in chunks] if args.body_only else [c["text"] for c in chunks]
    device = "cuda" if torch.cuda.is_available() else "cpu"
    print(f"Loaded {len(chunks)} chunks from {args.input}. Device={device}. Model={args.model}")

    model = SentenceTransformer(
        args.model,
        device=device,
        local_files_only=args.local_files_only,
        model_kwargs={"dtype": torch.float32},
    )
    embeddings = model.encode(
        texts,
        batch_size=args.batch_size,
        normalize_embeddings=True,
        show_progress_bar=True,
        convert_to_numpy=True,
    ).astype(np.float32)

    if args.mrl_dims:
        embeddings = truncate_mrl(embeddings, args.mrl_dims)

    meta_bytes, vec_bytes = write_v2_binary(args.output, chunks, embeddings, args.model)
    total_kb = args.output.stat().st_size / 1024.0
    print(
        f"Wrote {args.output}: total={total_kb:.1f} KB "
        f"(meta={meta_bytes/1024:.1f} KB, vectors={vec_bytes/1024:.1f} KB, dims={embeddings.shape[1]})"
    )

    if args.eval:
        read_v2_and_eval(args.output, chunks, model, CH1_EVAL_QUERIES, mrl_dims=args.mrl_dims)


if __name__ == "__main__":
    main()
