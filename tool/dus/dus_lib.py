"""Shared helpers of the DUS question-bank tools (no network, no secrets)."""
import hashlib
import json
import re

TR = str.maketrans("çğıöşüÇĞİÖŞÜ", "cgiosuCGIOSU")

LETTERS = "ABCDEF"

# Options that mention other options break when the order changes.
_REFERS = re.compile(
    r"(\b[A-F]\s*(ve|veya|ile|,)\s*[A-F]\b|yukarıdakilerin\s+(hepsi|tümü)|hepsi|tümü|hiçbiri|"
    r"yukarıdaki(ler)?|[A-F]\s*şıkkı|seçenek\s*[A-F]\b)",
    re.IGNORECASE,
)


def slug(text: str) -> str:
    t = text.translate(TR).lower()
    t = re.sub(r"[^a-z0-9]+", "-", t).strip("-")
    return t


def topic_id(branch: str, title: str) -> str:
    return f"{branch}.{slug(title)}"


def options_reorderable(options: list[dict]) -> bool:
    """False when an option text refers to another option or to 'all/none of the above'."""
    return not any(_REFERS.search(o["text"]) for o in options)


def content_hash(stem: str, statements, options: list[dict], key: str) -> str:
    body = json.dumps(
        {"stem": " ".join(stem.split()), "statements": statements, "options": options, "key": key},
        ensure_ascii=False, sort_keys=True,
    )
    return hashlib.sha256(body.encode("utf-8")).hexdigest()
