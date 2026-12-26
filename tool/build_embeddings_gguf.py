#!/usr/bin/env python3
"""Encode gita/clean_chunks.jsonl using an ungated EmbeddingGemma GGUF model
so index vectors match Flutter's on-device LlamaEmbeddingBackend 1:1.

No Hugging Face token required! Uses unsloth/embeddinggemma-300m-GGUF.

Example (Colab GPU or local CPU):
    pip install llama-cpp-python huggingface-hub numpy
    python3 tool/build_embeddings_gguf.py \
        --input gita/clean_chunks.jsonl \
        --output gita/embeddings_v2.bin \
        --mrl-dims 512 \
        --body-only
"""

from __future__ import annotations

import argparse
from pathlib import Path

import numpy as np
from huggingface_hub import hf_hub_download
from llama_cpp import Llama

from build_embeddings_v2 import (
    load_chunks,
    strip_chunk_header,
    truncate_mrl,
    write_v2_binary,
)

DEFAULT_REPO = "unsloth/embeddinggemma-300m-GGUF"
DEFAULT_FILE = "embeddinggemma-300M-Q8_0.gguf"


def l2_normalize(mat: np.ndarray) -> np.ndarray:
    norms = np.linalg.norm(mat, axis=1, keepdims=True)
    norms = np.where(norms > 0, norms, 1.0)
    return (mat / norms).astype(np.float32)


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Build GITA v2 embeddings with ungated EmbeddingGemma GGUF."
    )
    parser.add_argument("--input", type=Path, default=Path("gita/clean_chunks.jsonl"))
    parser.add_argument("--output", type=Path, default=Path("gita/embeddings_v2.bin"))
    parser.add_argument("--repo", default=DEFAULT_REPO)
    parser.add_argument("--file", default=DEFAULT_FILE)
    parser.add_argument("--model-path", type=Path, default=None, help="Optional local .gguf path.")
    parser.add_argument("--mrl-dims", type=int, default=512, help="MRL truncation dims (256, 512, or 768).")
    parser.add_argument("--n-ctx", type=int, default=2048)
    parser.add_argument("--n-gpu-layers", type=int, default=-1, help="-1 uses all GPU layers when available.")
    parser.add_argument("--body-only", action="store_true")
    args = parser.parse_args()

    model_path = (
        str(args.model_path)
        if args.model_path
        else hf_hub_download(repo_id=args.repo, filename=args.file)
    )
    print(f"Loading GGUF embedder: {model_path}")
    llm = Llama(
        model_path=model_path,
        embedding=True,
        n_ctx=args.n_ctx,
        n_gpu_layers=args.n_gpu_layers,
        verbose=False,
    )

    chunks = load_chunks(args.input)
    texts = [strip_chunk_header(c) for c in chunks] if args.body_only else [c["text"] for c in chunks]
    print(f"Encoding {len(texts)} chunks...")

    vectors: list[np.ndarray] = []
    for i, text in enumerate(texts, 1):
        resp = llm.create_embedding(text)
        vec = np.asarray(resp["data"][0]["embedding"], dtype=np.float32)
        vectors.append(vec)
        if i % 250 == 0 or i == len(texts):
            print(f"  {i}/{len(texts)}")

    mat = l2_normalize(np.vstack(vectors))
    if args.mrl_dims and args.mrl_dims < mat.shape[1]:
        mat = truncate_mrl(mat, args.mrl_dims)

    model_label = f"{args.repo}/{args.file}"
    meta_bytes, vec_bytes = write_v2_binary(args.output, chunks, mat, model_label)
    total_kb = args.output.stat().st_size / 1024.0
    print(
        f"Wrote {args.output}: total={total_kb:.1f} KB "
        f"(meta={meta_bytes/1024:.1f} KB, vectors={vec_bytes/1024:.1f} KB, dims={mat.shape[1]})"
    )


if __name__ == "__main__":
    main()
