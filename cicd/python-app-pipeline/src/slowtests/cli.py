"""Command line: slowtests REPORT [--top N]."""

from __future__ import annotations

import argparse
import sys
from importlib.metadata import PackageNotFoundError, version
from pathlib import Path

from slowtests.junit import ReportError, load_timings, slowest

EXIT_REPORT_ERROR = 1  # argparse exits with 2 on bad arguments


def main(argv: list[str] | None = None) -> int:
    args = _parser().parse_args(argv)
    try:
        timings = load_timings(args.report)
    except ReportError as exc:
        print(f"slowtests: {exc}", file=sys.stderr)
        return EXIT_REPORT_ERROR

    if not timings:
        print(f"slowtests: no test cases in {args.report}", file=sys.stderr)
    for timing in slowest(timings, args.top):
        print(f"{timing.seconds:9.3f}s  {timing.name}")
    return 0


def _parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="slowtests",
        description="List the slowest test cases in a JUnit XML report.",
        epilog="exit status: 0 listed, 1 report unreadable or not JUnit, 2 bad arguments",
    )
    parser.add_argument("report", type=Path, help="JUnit XML file, e.g. from pytest --junitxml")
    parser.add_argument(
        "-n",
        "--top",
        type=_positive_int,
        default=10,
        metavar="N",
        help="how many test cases to list (default: 10)",
    )
    parser.add_argument("--version", action="version", version=f"%(prog)s {_installed_version()}")
    return parser


def _positive_int(text: str) -> int:
    try:
        value = int(text)
    except ValueError:
        raise argparse.ArgumentTypeError(f"not a whole number: {text!r}") from None
    if value < 1:
        raise argparse.ArgumentTypeError(f"must be at least 1, got {value}")
    return value


def _installed_version() -> str:
    try:
        return version("slowtests")
    except PackageNotFoundError:
        return "unknown"
