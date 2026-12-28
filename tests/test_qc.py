"""Tests for oncovar qc."""

import gzip

import pytest

from oncovar import qc


def test_minimum_limit():
    assert qc.check_minimum(200, 200) == "PASS"
    assert qc.check_minimum(199.9, 200) == "FAIL"


def test_concordance_limits():
    assert qc.check_minimum(0.95, 0.95, 0.6) == "PASS"
    assert qc.check_minimum(0.949, 0.95, 0.6) == "WARN"
    assert qc.check_minimum(0.6, 0.95, 0.6) == "WARN"
    assert qc.check_minimum(0.599, 0.95, 0.6) == "FAIL"


def test_final_result_is_the_worst_one():
    passed = ("tumor", "Q30 %", 97, ">= 85", "PASS")
    warned = ("pair", "contamination %", 1.7, "<= 1", "WARN")
    failed = ("tumor", "mean coverage", 88, ">= 200", "FAIL")

    assert qc.final_result([passed, passed]) == "PASS"
    assert qc.final_result([passed, warned]) == "WARN"
    assert qc.final_result([passed, warned, failed]) == "FAIL"


def test_regions_percent(tmp_path):
    regions = tmp_path / "tumor.regions.bed.gz"
    with gzip.open(regions, "wt") as file:
        file.write("chr1\t0\t100\t50.0\n")
        file.write("chr1\t200\t300\t100.0\n")
        file.write("chr1\t400\t500\t150.0\n")
        file.write("chr1\t600\t700\t300.0\n")

    assert qc.read_regions_percent(regions, 100) == 75


def test_contamination_is_a_percentage(tmp_path):
    table = tmp_path / "contamination.table"
    table.write_text("sample\tcontamination\terror\ntumor\t0.02\t0.001\n")

    assert qc.read_contamination_percent(table, "tumor") == pytest.approx(2)


def test_contamination_not_measured_is_an_error(tmp_path):
    table = tmp_path / "contamination.table"
    table.write_text("sample\tcontamination\terror\ntumor\t0.0\t1.0\n")

    with pytest.raises(ValueError, match="not measured"):
        qc.read_contamination_percent(table, "tumor")


def test_contamination_limits():
    assert qc.check_maximum(1, 1, 2.5) == "PASS"
    assert qc.check_maximum(1.7, 1, 2.5) == "WARN"
    assert qc.check_maximum(2.5, 1, 2.5) == "FAIL"
