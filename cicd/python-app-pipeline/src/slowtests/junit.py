"""Read per-test timings from a JUnit XML report."""

from __future__ import annotations

import xml.etree.ElementTree as ET
from collections.abc import Iterable
from dataclasses import dataclass
from pathlib import Path


class ReportError(Exception):
    """The report can't be read, isn't XML, or isn't a JUnit report."""


@dataclass(frozen=True)
class Timing:
    """How long one test case took."""

    name: str
    seconds: float


def load_timings(path: Path) -> list[Timing]:
    """Return one Timing per <testcase> element, in report order."""
    try:
        root = ET.parse(path).getroot()
    except OSError as exc:
        raise ReportError(f"cannot read {path}: {exc.strerror or exc}") from exc
    except ET.ParseError as exc:
        raise ReportError(f"{path} is not valid XML: {exc}") from exc

    if root.tag not in ("testsuites", "testsuite"):
        raise ReportError(f"{path} is not a JUnit report (root element is <{root.tag}>)")

    return [_timing(case) for case in root.iter("testcase")]


def slowest(timings: Iterable[Timing], top: int) -> list[Timing]:
    """Return the `top` slowest timings, slowest first.

    Equal times keep their report order: sorted() stays stable with reverse=True.
    """
    return sorted(timings, key=lambda timing: timing.seconds, reverse=True)[:top]


def _timing(case: ET.Element) -> Timing:
    name = case.get("name", "<unnamed>")
    classname = case.get("classname")
    full_name = f"{classname}::{name}" if classname else name

    raw = case.get("time", "0")
    try:
        seconds = float(raw)
    except ValueError:
        raise ReportError(f"test {full_name} has a non-numeric time: {raw!r}") from None
    return Timing(full_name, seconds)
