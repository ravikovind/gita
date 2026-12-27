#!/usr/bin/env python3
"""Clean, deduplicate, attribute, and chunk Bhagavad Gita JSON data into JSONL.

Prototype on Chapter 1 first:
    python3 tool/build_chunks.py --input scaling --output scaling/clean_chunks.jsonl

Then scale to all 18 chapters:
    python3 tool/build_chunks.py --input gita --output gita/clean_chunks.jsonl
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

COMMENTARY_SOURCES: dict[str, dict[str, str | None]] = {
    "scetsga": {
        "lang": "en",
        "author": "Adi Shankaracharya",
        "translator": "Swami Gambirananda Ji",
        "tradition": "Advaita Vedanta",
    },
    "scetssa": {
        "lang": "en",
        "author": "Sri Ramanujacharya",
        "translator": None,
        "tradition": "Vishishtadvaita",
    },
    "chakravarthi": {
        "lang": "en",
        "author": "Sri Vishvanatha Chakravarti Thakur",
        "translator": None,
        "tradition": "Gaudiya Vaishnava",
    },
    "brahma": {
        "lang": "en",
        "author": "Baladeva Vidyabhusana",
        "translator": None,
        "tradition": "Brahma Vaishnava Sampradaya",
    },
    "rudra": {
        "lang": "en",
        "author": "Rudra Vaishnava Sampradaya",
        "translator": None,
        "tradition": "Rudra Vaishnava Sampradaya",
    },
    "ecssa": {
        "lang": "en",
        "author": "Swami Sivananda Ji",
        "translator": None,
        "tradition": "Divine Life Society",
    },
    "hcsrsd": {
        "lang": "hi",
        "author": "Swami Ramsukhdas Ji",
        "translator": None,
        "tradition": "Gita Press",
    },
    "hcsca": {
        "lang": "hi",
        "author": "Swami Chinmayananda Ji",
        "translator": None,
        "tradition": "Chinmaya Mission",
    },
}

SPEAKER_PATTERNS: list[tuple[re.Pattern[str], str]] = [
    (re.compile(r"धृतराष्ट्र\s*उवाच|dhritaraashtra\s+uvaacha|dhrtarastra\s+said", re.I), "Dhritarashtra"),
    (re.compile(r"सञ्जय\s*उवाच|संजय\s*उवाच|sanjaya\s+uvaacha|sanjaya\s+said", re.I), "Sanjaya"),
    (re.compile(r"अर्जुन\s*उवाच|arjuna\s+uvaacha|arjuna\s+said", re.I), "Arjuna"),
    (re.compile(r"श्री\s*भगवानुवाच|भगवानुवाच|shri\s+bhagavaan\s*uvaacha|sri\s+bhagavan\s*uvaacha|the\s+blessed\s+lord\s+said", re.I), "Krishna"),
]

STUB_PATTERNS = re.compile(
    r"^(?:no\s+commentary\.?|there\s+is\s+no\s+commentary|no\s+commentary\s+by|"
    r"sri\s+sankaracharya\s+did\s+not\s+comment|see\s+comment\s+under|"
    r"commentary\s+not\s+available|rudra\s+vaisnava\s+sampradaya.*no\s+commentary|"
    r"इस\s+श्लोक\s+पर\s+कोई\s+टीका\s+नहीं)",
    re.I,
)

SPEAKER_HI: dict[str, str] = {
    "Dhritarashtra": "धृतराष्ट्र",
    "Sanjaya": "संजय",
    "Arjuna": "अर्जुन",
    "Krishna": "श्रीकृष्ण",
}

OCR_FIXES: list[tuple[re.Pattern[str], str]] = [
    (re.compile(r"\bconer(ed|ing|s|or|ors)?\b"), lambda m: "conquer" + (m.group(1) or "")),
    (re.compile(r"\bConer(ed|ing|s|or|ors)?\b"), lambda m: "Conquer" + (m.group(1) or "")),
    (re.compile(r"\badeacy\b"), "adequacy"),
    (re.compile(r"\binadeacy\b"), "inadequacy"),
    (re.compile(r"\bdespondecny\b"), "despondency"),
    (re.compile(r"\bwordly\b"), "worldly"),
    (re.compile(r"\bcuse\b"), "cause"),
]

FOOTNOTE_RE = re.compile(r"\(\s*टिप्पणी\s*प\s*[0०]\s*[\d.]+\s*\)")
VERSE_PREFIX_RE = re.compile(
    r"^\s*(?:[।॥]+\s*\d{1,2}\s*[.।]\s*\d{1,2}(?:\s*[-–]\s*\d{1,2}\s*[.।]\s*\d{1,2})?\s*[।॥]*|"
    r"\d{1,2}\s*\.\s*\d{1,2}(?:\s*[-–]\s*\d{1,2}\s*\.\s*\d{1,2})?\s*\.?|\d{1,2}\s*[।॥]+)\s*"
)
VERSE_SUFFIX_RE = re.compile(r"\s*[।॥]+\s*\d{1,2}\s*[.।]\s*\d{1,2}\s*[।॥]*\s*$")
BRAHMA_DISCLAIMER_RE = re.compile(
    r"^\s*madhvacarya\s+has\s+no\s+commentary\s*so\s+we\s+present\s*baladeva\s*vidyabhusanas\.?\s*",
    re.I,
)
ECSSA_COMMENTARY_SPLIT_RE = re.compile(r"\bcommentary\b\s*[:\-–—]?\s*", re.I)
DEV_UVACHA_GLUE_RE = re.compile(r"(उवाच)([\u0900-\u097f])")
CAMEL_GLUE_RE = re.compile(r"\b(said|says|asked|replied|spoke)([A-Z])")
SENT_PUNCT_SPACE_RE = re.compile(r"([.,;:])([A-Za-z])")
HI_CORRUPT_QMARK_RE = re.compile(r"([\u0900-\u097f])\?(?=\s+[\u0900-\u097f])")


def apply_ocr_fixes(text: str) -> str:
    for pattern, repl in OCR_FIXES:
        text = pattern.sub(repl, text)
    return text


def build_vocab_from_clean_corpus(chapters: list[dict], shlokas_data: list[dict], comm_by_ref: dict[tuple[int, int], dict]) -> dict[str, float]:
    """Builds a log-probability word frequency dict from clean English/Sanskrit Gita text."""
    import math
    freq: Counter[str] = Counter()
    def feed(t: str) -> None:
        for w in re.findall(r"[A-Za-z]+", t.lower()):
            if len(w) <= 22:
                freq[w] += 1
    for c in chapters:
        feed(str((c.get("summary") or {}).get("en") or ""))
        feed(str(c.get("translation") or ""))
    for ch in shlokas_data:
        for v in ch["shlokas"]:
            feed(str(v.get("transliteration") or ""))
    for v in comm_by_ref.values():
        for k in ("etssa", "etsga", "etdss", "scetsga", "scetssa", "chakravarthi"):
            feed(str(v.get(k) or ""))
    total = max(1, sum(freq.values()))
    return {w: math.log(cnt / total) for w, cnt in freq.items() if cnt >= 2 or len(w) == 1}


def split_glued_token(token: str, vocab: dict[str, float]) -> str:
    """DP splitter for PDF-glued ASCII words (len >= 22) using corpus log-probs."""
    if len(token) < 22 or not token.isalpha():
        return token
    low = token.lower()
    if low in vocab:
        return token
    n = len(low)
    unk_penalty = -18.0
    dp = [(-1e18, 0)] * (n + 1)
    dp[0] = (0.0, 0)
    for i in range(1, n + 1):
        best_score, best_j = -1e18, i - 1
        for j in range(max(0, i - 22), i):
            piece = low[j:i]
            if piece in vocab:
                sc = dp[j][0] + vocab[piece]
            elif len(piece) <= 10:
                sc = dp[j][0] + unk_penalty - 0.5 * len(piece)
            else:
                continue
            if sc > best_score:
                best_score, best_j = sc, j
        dp[i] = (best_score, best_j)
    parts: list[str] = []
    idx = n
    while idx > 0:
        j = dp[idx][1]
        parts.append(token[j:idx])
        idx = j
    parts.reverse()
    return " ".join(parts)


def repair_pdf_glue(text: str, vocab: dict[str, float]) -> str:
    return re.sub(r"[A-Za-z]{22,}", lambda m: split_glued_token(m.group(0), vocab), text)


def normalize_whitespace(text: str) -> str:
    text = text.replace("\u00a0", " ").replace("\r\n", "\n").replace("\r", "\n")
    text = re.sub(r"[ \t]+", " ", text)
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text.strip()


def clean_shlok(text: str) -> str:
    if not text:
        return ""
    text = normalize_whitespace(text)
    text = VERSE_SUFFIX_RE.sub("", text)
    text = DEV_UVACHA_GLUE_RE.sub(r"\1 \2", text)
    text = text.replace("।", "। ").replace("॥", "॥ ")
    return normalize_whitespace(text)


def clean_translation(text: str, lang: str) -> str:
    if not text:
        return ""
    text = normalize_whitespace(text)
    text = VERSE_PREFIX_RE.sub("", text)
    text = VERSE_SUFFIX_RE.sub("", text)
    text = FOOTNOTE_RE.sub("", text)
    text = text.replace("\n", " ")
    if lang == "en":
        text = CAMEL_GLUE_RE.sub(r"\1 \2", text)
        text = SENT_PUNCT_SPACE_RE.sub(r"\1 \2", text)
        text = apply_ocr_fixes(text)
    else:
        # Remove trailing standalone legacy danda artifacts.
        text = re.sub(r"[।॥]+\s*$", "।", text)
        # Replace legacy font '?' used as comma/pause between Hindi clauses
        # when no Hindi question word precedes it closely.
        text = re.sub(r"(?<!क्या)(?<!कहाँ)(?<!कब)(?<!क्यों)(?<!कैसे)(?<!कौन)([\u0900-\u097f])\?(?=\s+[\u0900-\u097f])", r"\1,", text)
    return normalize_whitespace(text)


def clean_commentary(
    text: str,
    source_key: str,
    lang: str,
    vocab: dict[str, float] | None = None,
) -> str:
    if not text:
        return ""
    text = normalize_whitespace(text)
    if source_key == "brahma":
        text = BRAHMA_DISCLAIMER_RE.sub("", text)
    if source_key == "ecssa":
        parts = ECSSA_COMMENTARY_SPLIT_RE.split(text, maxsplit=1)
        if len(parts) < 2:
            return ""
        text = parts[1]
    text = VERSE_PREFIX_RE.sub("", text)
    text = FOOTNOTE_RE.sub("", text)
    if source_key == "hcsrsd":
        text = re.sub(r"^\s*व्याख्या\s*[:\-–—]?\s*", "", text)
    if lang == "en":
        text = CAMEL_GLUE_RE.sub(r"\1 \2", text)
        text = SENT_PUNCT_SPACE_RE.sub(r"\1 \2", text)
        text = re.sub(r"([A-Za-z])\?(?=\s+[a-z])", r"\1,", text)
        if vocab and source_key in ("brahma", "rudra", "ecssa"):
            text = repair_pdf_glue(text, vocab)
        text = apply_ocr_fixes(text)
    text = normalize_whitespace(text)
    if len(text) < 25 or STUB_PATTERNS.search(text):
        return ""
    return text


def detect_speaker(shlok: str, translit: str, etsga: str) -> str | None:
    sample = f"{shlok} | {translit} | {etsga}"
    for pattern, speaker in SPEAKER_PATTERNS:
        if pattern.search(sample):
            return speaker
    return None


def format_citation(chapter: int, verses: list[int]) -> str:
    vs = sorted(set(verses))
    if not vs:
        return f"BG {chapter}"
    if len(vs) == 1:
        return f"BG {chapter}.{vs[0]}"
    # Detect contiguous ranges.
    ranges: list[str] = []
    start = prev = vs[0]
    for v in vs[1:]:
        if v == prev + 1:
            prev = v
        else:
            ranges.append(f"{chapter}.{start}" if start == prev else f"{chapter}.{start}-{prev}")
            start = prev = v
    ranges.append(f"{chapter}.{start}" if start == prev else f"{chapter}.{start}-{prev}")
    return "BG " + ", ".join(ranges)


def split_sentences(text: str) -> list[str]:
    # Split on paragraph breaks, Devanagari danda, or English sentence end.
    raw = re.split(r"(?<=[।॥.!?])\s+|\n{1,}", text)
    return [s.strip() for s in raw if s and s.strip()]


def chunk_text(text: str, target_chars: int = 700, overlap_chars: int = 100) -> list[str]:
    if len(text) <= target_chars:
        return [text]

    sentences = split_sentences(text)
    chunks: list[str] = []
    current: list[str] = []
    cur_len = 0

    for sent in sentences:
        # Handle unusually long single sentence without punctuation.
        if len(sent) > target_chars * 1.4:
            if current:
                chunks.append(" ".join(current))
                current, cur_len = [], 0
            start = 0
            while start < len(sent):
                end = min(len(sent), start + target_chars)
                if end < len(sent):
                    sp = sent.rfind(" ", start + target_chars // 2, end)
                    if sp > start:
                        end = sp
                chunks.append(sent[start:end].strip())
                if end >= len(sent):
                    break
                start = max(start + 1, end - overlap_chars)
            continue

        if current and cur_len + len(sent) + 1 > target_chars:
            chunks.append(" ".join(current))
            # Carry trailing sentences up to overlap_chars.
            overlap: list[str] = []
            ov_len = 0
            for prev in reversed(current):
                if ov_len + len(prev) + 1 > overlap_chars and overlap:
                    break
                overlap.insert(0, prev)
                ov_len += len(prev) + 1
            current = overlap
            cur_len = sum(len(x) + 1 for x in current)

        current.append(sent)
        cur_len += len(sent) + 1

    if current:
        tail = " ".join(current)
        if chunks and len(tail) < 120:
            chunks[-1] = f"{chunks[-1]} {tail}"
        else:
            chunks.append(tail)

    return chunks


def text_hash(text: str) -> str:
    norm = re.sub(r"\s+", " ", text).strip().lower()
    return hashlib.sha1(norm.encode("utf-8")).hexdigest()


def build_chunks(
    gita_dir: Path,
    target_chars: int = 700,
    overlap_chars: int = 100,
    exclude_sources: set[str] | None = None,
    repair_glue: bool = True,
) -> tuple[list[dict], dict]:
    excluded = exclude_sources or set()
    chapters = json.loads((gita_dir / "chapters.json").read_text(encoding="utf-8"))
    shlokas_data = json.loads((gita_dir / "shlokas.json").read_text(encoding="utf-8"))
    commentary_data = json.loads((gita_dir / "commentary.json").read_text(encoding="utf-8"))

    chapter_meta = {int(c["chapter_number"]): c for c in chapters}
    comm_by_ref: dict[tuple[int, int], dict] = {}
    for ch in commentary_data:
        cn = int(ch["chapter_number"])
        for v in ch["shlokas"]:
            comm_by_ref[(cn, int(v["verse_number"]))] = v

    vocab = build_vocab_from_clean_corpus(chapters, shlokas_data, comm_by_ref) if repair_glue else None

    chunks: list[dict] = []
    stats = Counter()

    # 1. Chapter summary chunks (EN + HI).
    for cn, c in sorted(chapter_meta.items()):
        ch_name = c.get("translation") or c.get("name") or f"Chapter {cn}"
        ch_hi = c.get("name") or ""
        meaning = c.get("meaning") or {}
        summary = c.get("summary") or {}
        for lang in ("en", "hi"):
            s_text = normalize_whitespace(str(summary.get(lang) or ""))
            if not s_text:
                continue
            m_text = normalize_whitespace(str(meaning.get(lang) or ""))
            header = (
                f"Bhagavad Gita Chapter {cn}: {ch_name} ({ch_hi}) — {m_text}."
                if lang == "en"
                else f"श्रीमद् भगवद् गीता अध्याय {cn}: {ch_hi} ({ch_name}) — {m_text}।"
            )
            chunks.append({
                "chunk_id": f"BG-{cn}:summary:{lang}",
                "chunk_type": "chapter_summary",
                "chapter": cn,
                "verses": [],
                "citation": f"BG Chapter {cn}",
                "chapter_name": ch_name,
                "chapter_meaning": m_text,
                "speaker": None,
                "lang": lang,
                "source_key": f"chapter_summary_{lang}",
                "author": "Editorial Summary",
                "translator": None,
                "tradition": None,
                "text": f"{header}\n{s_text}",
            })
            stats["chapter_summary"] += 1

    # Track grouped deduplication for word_meaning and commentary across chapters.
    wm_groups: dict[tuple[int, str], dict] = {}
    comm_groups: dict[tuple[int, str, str], dict] = {}

    # 2. Per-verse core chunks (verse_en, verse_hi) + collect dedup groups.
    for ch in shlokas_data:
        cn = int(ch["chapter_number"])
        c_meta = chapter_meta.get(cn, {})
        ch_name = c_meta.get("translation") or c_meta.get("name") or f"Chapter {cn}"
        ch_meaning_en = normalize_whitespace(str((c_meta.get("meaning") or {}).get("en") or ""))
        ch_meaning_hi = normalize_whitespace(str((c_meta.get("meaning") or {}).get("hi") or ""))
        active_speaker: str | None = None

        for v in ch["shlokas"]:
            vn = int(v["verse_number"])
            comm = comm_by_ref.get((cn, vn), {})

            shlok = clean_shlok(str(v.get("shlok") or ""))
            translit = normalize_whitespace(str(v.get("transliteration") or "")).replace("\n", " ")
            etssa = clean_translation(str(comm.get("etssa") or ""), "en")
            etsga = clean_translation(str(comm.get("etsga") or ""), "en")
            htstma = clean_translation(str(comm.get("htstma") or ""), "hi")
            htsrsd = clean_translation(str(comm.get("htsrsd") or ""), "hi")

            detected = detect_speaker(shlok, translit, etsga or etssa)
            if detected:
                active_speaker = detected

            speaker_en = f"Speaker: {active_speaker}. " if active_speaker else ""
            speaker_hi = f"वक्ता: {SPEAKER_HI.get(active_speaker, active_speaker)}. " if active_speaker else ""
            citation = f"BG {cn}.{vn}"

            # verse_en
            en_parts = [f"{citation} ({ch_name} — {ch_meaning_en}). {speaker_en}".strip()]
            if translit:
                en_parts.append(f"Sanskrit (transliteration): {translit}")
            if etssa:
                en_parts.append(f"Translation (Swami Sivananda Ji): {etssa}")
            if etsga and etsga != etssa:
                en_parts.append(f"Translation (Swami Gambirananda Ji): {etsga}")
            chunks.append({
                "chunk_id": f"BG-{cn}.{vn}:verse:en",
                "chunk_type": "verse_en",
                "chapter": cn,
                "verses": [vn],
                "citation": citation,
                "chapter_name": ch_name,
                "chapter_meaning": ch_meaning_en,
                "speaker": active_speaker,
                "lang": "en",
                "source_key": "etssa+etsga",
                "author": "Swami Sivananda Ji; Swami Gambirananda Ji",
                "translator": None,
                "tradition": "Core Translation",
                "text": "\n".join(en_parts),
            })
            stats["verse_en"] += 1

            # verse_hi
            hi_parts = [f"{citation} ({ch_name} — {ch_meaning_hi}). {speaker_hi}".strip()]
            if shlok:
                hi_parts.append(f"श्लोक: {shlok}")
            if htstma:
                hi_parts.append(f"अनुवाद (स्वामी तेजोमयानन्द जी): {htstma}")
            if htsrsd and htsrsd != htstma:
                hi_parts.append(f"अनुवाद (स्वामी रामसुखदास जी): {htsrsd}")
            chunks.append({
                "chunk_id": f"BG-{cn}.{vn}:verse:hi",
                "chunk_type": "verse_hi",
                "chapter": cn,
                "verses": [vn],
                "citation": citation,
                "chapter_name": ch_name,
                "chapter_meaning": ch_meaning_hi,
                "speaker": active_speaker,
                "lang": "hi",
                "source_key": "htstma+htsrsd",
                "author": "Swami Tejomayananda Ji; Swami Ramsukhdas Ji",
                "translator": None,
                "tradition": "Core Translation",
                "text": "\n".join(hi_parts),
            })
            stats["verse_hi"] += 1

            # Collect deduplicated word_meaning (Prabhupada).
            wm = normalize_whitespace(str(v.get("englishmeaning") or ""))
            if len(wm) >= 20:
                key = (cn, text_hash(wm))
                if key not in wm_groups:
                    wm_groups[key] = {
                        "chapter": cn,
                        "chapter_name": ch_name,
                        "chapter_meaning": ch_meaning_en,
                        "speaker": active_speaker,
                        "verses": [vn],
                        "text": wm,
                    }
                else:
                    wm_groups[key]["verses"].append(vn)
                    stats["wm_dupes_collapsed"] += 1

            # Collect deduplicated, stub-filtered commentary groups.
            for src_key, meta in COMMENTARY_SOURCES.items():
                if src_key in excluded:
                    continue
                raw = str(comm.get(src_key) or "")
                if not raw.strip():
                    continue
                cleaned = clean_commentary(raw, src_key, str(meta["lang"]), vocab=vocab)
                if not cleaned:
                    stats[f"stub_dropped:{src_key}"] += 1
                    continue
                gkey = (cn, src_key, text_hash(cleaned))
                if gkey not in comm_groups:
                    comm_groups[gkey] = {
                        "chapter": cn,
                        "chapter_name": ch_name,
                        "chapter_meaning": ch_meaning_en if meta["lang"] == "en" else ch_meaning_hi,
                        "speaker": active_speaker,
                        "source_key": src_key,
                        "meta": meta,
                        "verses": [vn],
                        "text": cleaned,
                    }
                else:
                    comm_groups[gkey]["verses"].append(vn)
                    stats[f"dupe_collapsed:{src_key}"] += 1

    # 3. Emit deduplicated word_meaning chunks.
    for grp in wm_groups.values():
        cn = grp["chapter"]
        vs = sorted(set(grp["verses"]))
        cit = format_citation(cn, vs)
        label = re.sub(r"[,\s]+", "_", cit.strip())
        chunks.append({
            "chunk_id": f"{label}:word_meaning",
            "chunk_type": "word_meaning",
            "chapter": cn,
            "verses": vs,
            "citation": cit,
            "chapter_name": grp["chapter_name"],
            "chapter_meaning": grp["chapter_meaning"],
            "speaker": grp["speaker"],
            "lang": "en",
            "source_key": "englishmeaning",
            "author": "Srila Prabhupada",
            "translator": None,
            "tradition": "Bhagavad Gita As It Is",
            "text": f"{cit} ({grp['chapter_name']}) word-by-word meanings: {grp['text']}",
        })
        stats["word_meaning"] += 1

    # 4. Emit deduplicated, sentence-chunked commentary chunks.
    for grp in comm_groups.values():
        cn = grp["chapter"]
        vs = sorted(set(grp["verses"]))
        cit = format_citation(cn, vs)
        label = re.sub(r"[,\s]+", "_", cit.strip())
        src_key = grp["source_key"]
        meta = grp["meta"]
        author = meta["author"]
        parts = chunk_text(grp["text"], target_chars=target_chars, overlap_chars=overlap_chars)
        for idx, body in enumerate(parts):
            if len(body.strip()) < 25:
                continue
            header = f"{cit} ({grp['chapter_name']}) — {author} ({meta['tradition']}):"
            chunks.append({
                "chunk_id": f"{label}:{src_key}:{idx}",
                "chunk_type": "commentary",
                "chapter": cn,
                "verses": vs,
                "citation": cit,
                "chapter_name": grp["chapter_name"],
                "chapter_meaning": grp["chapter_meaning"],
                "speaker": grp["speaker"],
                "lang": meta["lang"],
                "source_key": src_key,
                "author": author,
                "translator": meta["translator"],
                "tradition": meta["tradition"],
                "text": f"{header}\n{body}",
            })
            stats["commentary"] += 1
            stats[f"comm_chunks:{src_key}"] += 1

    return chunks, dict(stats)


def main() -> None:
    parser = argparse.ArgumentParser(description="Build cleaned multi-chunk Gita JSONL.")
    parser.add_argument("--input", type=Path, default=Path("scaling"), help="Input dir (scaling or gita).")
    parser.add_argument("--output", type=Path, default=Path("scaling/clean_chunks.jsonl"), help="Output JSONL path.")
    parser.add_argument("--target-chars", type=int, default=700, help="Target commentary chunk size in chars.")
    parser.add_argument("--overlap-chars", type=int, default=100, help="Overlap between split commentary chunks.")
    parser.add_argument(
        "--exclude-sources",
        default="",
        help="Comma-separated commentary source keys to exclude (e.g. brahma,rudra).",
    )
    parser.add_argument("--no-repair-glue", action="store_true", help="Disable PDF-glued word repair.")
    args = parser.parse_args()

    exclude_set = {s.strip() for s in args.exclude_sources.split(",") if s.strip()}
    chunks, stats = build_chunks(
        args.input,
        args.target_chars,
        args.overlap_chars,
        exclude_sources=exclude_set,
        repair_glue=not args.no_repair_glue,
    )
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open("w", encoding="utf-8") as f:
        for ch in chunks:
            f.write(json.dumps(ch, ensure_ascii=False) + "\n")

    size_kb = args.output.stat().st_size / 1024.0
    print(f"Wrote {len(chunks)} chunks -> {args.output} ({size_kb:.1f} KB)")
    print("\nChunk counts by type:")
    for k in ("chapter_summary", "verse_en", "verse_hi", "word_meaning", "commentary"):
        print(f"  {k:16s}: {stats.get(k, 0)}")

    print("\nCommentary chunks by source:")
    for src in COMMENTARY_SOURCES:
        cnt = stats.get(f"comm_chunks:{src}", 0)
        dupes = stats.get(f"dupe_collapsed:{src}", 0)
        stubs = stats.get(f"stub_dropped:{src}", 0)
        print(f"  {src:12s}: chunks={cnt:4d}  dupes_collapsed={dupes:3d}  stubs_dropped={stubs:3d}")

    print(f"\nWord-meaning dupes collapsed: {stats.get('wm_dupes_collapsed', 0)}")
    print(f"Estimated int8 embeddings size: 384d={len(chunks)*390/1024:.1f} KB | 768d={len(chunks)*774/1024:.1f} KB")


if __name__ == "__main__":
    main()
