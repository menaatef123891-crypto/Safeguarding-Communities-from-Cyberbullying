from typing import Tuple

BANNED_KEYWORDS = {
    "bully",
    "stupid",
    "idiot",
    "hate",
    "kill",
    "trash",
    "loser",
    "shut up",
}


def compute_toxicity(content: str) -> float:
    text = content.lower()
    hits = sum(1 for word in BANNED_KEYWORDS if word in text)
    score = min(1.0, hits / max(len(BANNED_KEYWORDS), 1) * 2)
    return round(score, 3)


def is_flagged(score: float, threshold: float = 0.35) -> bool:
    return score >= threshold
