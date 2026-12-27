import pytest

from slowtests import cli

REPORT = """\
<testsuite name="unit">
  <testcase classname="tests.test_fast" name="test_fast" time="0.010"/>
  <testcase classname="tests.test_slow" name="test_slow" time="2.500"/>
  <testcase classname="tests.test_mid" name="test_mid" time="0.300"/>
</testsuite>
"""


@pytest.fixture
def report(tmp_path):
    path = tmp_path / "report.xml"
    path.write_text(REPORT, encoding="utf-8")
    return path


def test_lists_slowest_cases_first(report, capsys):
    assert cli.main([str(report), "--top", "2"]) == 0
    assert capsys.readouterr().out.splitlines() == [
        "    2.500s  tests.test_slow::test_slow",
        "    0.300s  tests.test_mid::test_mid",
    ]


def test_lists_ten_cases_by_default(tmp_path, capsys):
    cases = "".join(f'<testcase name="t{i}" time="{i}"/>' for i in range(12))
    path = tmp_path / "report.xml"
    path.write_text(f"<testsuite>{cases}</testsuite>", encoding="utf-8")
    assert cli.main([str(path)]) == 0
    assert len(capsys.readouterr().out.splitlines()) == 10


def test_report_without_cases_lists_nothing(tmp_path, capsys):
    path = tmp_path / "report.xml"
    path.write_text("<testsuites/>", encoding="utf-8")
    assert cli.main([str(path)]) == 0
    captured = capsys.readouterr()
    assert captured.out == ""
    assert "no test cases" in captured.err


def test_unreadable_report_exits_1(tmp_path, capsys):
    assert cli.main([str(tmp_path / "missing.xml")]) == cli.EXIT_REPORT_ERROR
    assert "cannot read" in capsys.readouterr().err


@pytest.mark.parametrize("value", ["0", "-3", "ten"])
def test_bad_top_value_exits_2(report, value):
    with pytest.raises(SystemExit) as exit_info:
        cli.main([str(report), "--top", value])
    assert exit_info.value.code == 2


def test_version_comes_from_package_metadata(monkeypatch, capsys):
    monkeypatch.setattr(cli, "version", lambda _name: "1.2.3")
    with pytest.raises(SystemExit) as exit_info:
        cli.main(["--version"])
    assert exit_info.value.code == 0
    assert capsys.readouterr().out.strip() == "slowtests 1.2.3"


def test_version_when_package_is_not_installed(monkeypatch, capsys):
    def not_installed(name):
        raise cli.PackageNotFoundError(name)

    monkeypatch.setattr(cli, "version", not_installed)
    with pytest.raises(SystemExit):
        cli.main(["--version"])
    assert capsys.readouterr().out.strip() == "slowtests unknown"
