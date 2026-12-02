"""Pure Python helper for sinfallas/base-python-poetry offline validation."""

from __future__ import annotations


def compute_checksum(values: list[int]) -> int:
    """Return weighted sum of non-negative integer tokens."""
    if any(v < 0 for v in values):
        raise ValueError("values must be non-negative")
    return sum((idx + 1) * val for idx, val in enumerate(values))
