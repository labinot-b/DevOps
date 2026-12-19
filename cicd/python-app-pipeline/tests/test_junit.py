from pathlib import Path

import pytest

from slowtests.junit import ReportError, Timing, load_timings, slowest


def write_report(tmp_path: Path, xml: str) -> Path:
    path = tmp_path / "report.xml"
    path.write_text(xml.strip(), encoding="utf-8")
    return path


def test_reads_cases_from_a_testsuites_root(tmp_path):
    report = write_report(
        tmp_path,
        """
        <testsuites>
          <testsuite name="pytest">
            <testcase classname="tests.test_a" name="test_one" time="0.25"/>
            <testcase classname="tests.test_b" name="test_two" time="1.5"/>
          </testsuite>
        </testsuites>
        """,
    )
    assert load_timings(report) == [
        Timing("tests.test_a::test_one", 0.25),
        Timing("tests.test_b::test_two", 1.5),
    ]


def test_reads_cases_from_a_single_testsuite_root(tmp_path):
    report = write_report(tmp_path, '<testsuite><testcase classname="c" name="t" time="2"/></testsuite>')
    assert load_timings(report) == [Timing("c::t", 2.0)]


def test_missing_time_counts_as_zero(tmp_path):
    report = write_report(tmp_path, '<testsuite><testcase classname="c" name="t"/></testsuite>')
    assert load_timings(report) == [Timing("c::t", 0.0)]


def test_case_without_classname_is_named_by_name_only(tmp_path):
    report = write_report(tmp_path, '<testsuite><testcase name="t" time="1"/></testsuite>')
    assert load_timings(report) == [Timing("t", 1.0)]


def test_non_numeric_time_is_an_error(tmp_path):
    report = write_report(tmp_path, '<testsuite><testcase classname="c" name="t" time="fast"/></testsuite>')
    with pytest.raises(ReportError, match="c::t has a non-numeric time"):
        load_timings(report)


def test_missing_file_is_an_error(tmp_path):
    with pytest.raises(ReportError, match="cannot read"):
        load_timings(tmp_path / "missing.xml")


def test_malformed_xml_is_an_error(tmp_path):
    report = write_report(tmp_path, "<testsuites><testsuite>")
    with pytest.raises(ReportError, match="not valid XML"):
        load_timings(report)


def test_other_xml_is_an_error(tmp_path):
    report = write_report(tmp_path, "<project/>")
    with pytest.raises(ReportError, match="not a JUnit report"):
        load_timings(report)


def test_slowest_sorts_by_time_and_keeps_top_n():
    timings = [Timing("a", 0.1), Timing("b", 3.0), Timing("c", 1.0)]
    assert slowest(timings, 2) == [Timing("b", 3.0), Timing("c", 1.0)]


def test_slowest_keeps_report_order_for_equal_times():
    timings = [Timing("first", 1.0), Timing("second", 1.0)]
    assert slowest(timings, 2) == timings
