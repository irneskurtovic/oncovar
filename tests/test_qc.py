"""Tests for oncovar qc."""

import gzip
import json

import pytest
import yaml
from typer.testing import CliRunner

from oncovar import qc
from oncovar.cli import app

TUMOR_LIMITS = {
    "q30_percent": 85,
    "mean_read_length": 70,
    "mean_coverage": 200,
    "region_coverage": 100,
    "regions_percent": 80,
}
PAIR_LIMITS = {
    "contamination_percent": 1,
    "contamination_percent_fail": 2.5,
    "concordance": 0.95,
    "concordance_fail": 0.6,
}


def write_results(folder, coverage, contamination=0.005, concordance=0.99):
    """Write a small results folder for one tumor-normal pair."""
    for name in ["fastp", "coverage", "mutect2", "somalier"]:
        (folder / name).mkdir()

    raw = {"total_reads": 10, "total_bases": 1000, "q30_bases": 900}
    report = {"summary": {"before_filtering": raw}}
    for sample in ["tumor", "normal"]:
        (folder / f"fastp/{sample}.fastp.json").write_text(json.dumps(report))

        summary = folder / f"coverage/{sample}.mosdepth.summary.txt"
        summary.write_text(f"chrom\tmean\ntotal_region\t{coverage}\n")
        with gzip.open(folder / f"coverage/{sample}.regions.bed.gz", "wt") as file:
            file.write(f"chr1\t0\t100\t{coverage}\n")

    table = folder / "mutect2/tumor_vs_normal.contamination.table"
    table.write_text(f"sample\tcontamination\terror\ntumor\t{contamination}\t0.001\n")

    pairs = folder / "somalier/somalier.pairs.tsv"
    pairs.write_text(
        f"#sample_a\tsample_b\tconcordance\ntumor\tnormal\t{concordance}\n"
    )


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


def test_q30_percent_of_raw_bases(tmp_path):
    raw = {"total_bases": 100, "q30_bases": 90}
    filtered = {"total_bases": 80, "q30_bases": 80}
    report = {"summary": {"before_filtering": raw, "after_filtering": filtered}}
    fastp_json = tmp_path / "tumor.fastp.json"
    fastp_json.write_text(json.dumps(report))

    assert qc.read_q30_percent(fastp_json) == pytest.approx(90)


def test_mean_length_of_raw_reads(tmp_path):
    raw = {"total_reads": 2, "total_bases": 200}
    filtered = {"total_reads": 2, "total_bases": 160}
    report = {"summary": {"before_filtering": raw, "after_filtering": filtered}}
    fastp_json = tmp_path / "tumor.fastp.json"
    fastp_json.write_text(json.dumps(report))

    assert qc.read_mean_read_length(fastp_json) == 100


def test_mean_coverage_of_target_regions(tmp_path):
    summary = tmp_path / "tumor.mosdepth.summary.txt"
    summary.write_text("chrom\tmean\ntotal\t5\ntotal_region\t120\n")

    assert qc.read_mean_coverage(summary) == 120


def test_concordance(tmp_path):
    pairs = tmp_path / "somalier.pairs.tsv"
    pairs.write_text(
        "#sample_a\tsample_b\trelatedness\tconcordance\ntumor\tnormal\t0.6\t0.99\n"
    )

    assert qc.read_concordance(pairs, "tumor", "normal") == 0.99


def test_concordance_sample_order_does_not_matter(tmp_path):
    pairs = tmp_path / "somalier.pairs.tsv"
    pairs.write_text("#sample_a\tsample_b\tconcordance\nnormal\ttumor\t0.99\n")

    assert qc.read_concordance(pairs, "tumor", "normal") == 0.99


def test_good_sample_passes_every_check(tmp_path):
    write_results(tmp_path, coverage=250)

    rows = qc.check_sample(tmp_path, "tumor", TUMOR_LIMITS)

    assert [row[4] for row in rows] == ["PASS", "PASS", "PASS", "PASS"]


def test_low_coverage_fails(tmp_path):
    write_results(tmp_path, coverage=88)

    rows = qc.check_sample(tmp_path, "tumor", TUMOR_LIMITS)

    assert [row[4] for row in rows] == ["PASS", "PASS", "FAIL", "FAIL"]
    assert qc.final_result(rows) == "FAIL"


def test_good_pair_passes_every_check(tmp_path):
    write_results(tmp_path, coverage=250)

    rows = qc.check_pair(tmp_path, "tumor", "normal", PAIR_LIMITS)

    assert [row[4] for row in rows] == ["PASS", "PASS"]


def test_bad_pair_fails_every_check(tmp_path):
    write_results(tmp_path, coverage=250, contamination=0.05, concordance=0.1)

    rows = qc.check_pair(tmp_path, "tumor", "normal", PAIR_LIMITS)

    assert [row[4] for row in rows] == ["FAIL", "FAIL"]


def test_write_table(tmp_path):
    passed = ("tumor", "Q30 %", 97, ">= 85", "PASS")
    failed = ("tumor", "mean coverage", 88, ">= 200", "FAIL")
    output = tmp_path / "qc.tsv"

    qc.write_table([passed, failed], output)

    assert output.read_text().splitlines() == [
        "sample\tcheck\tvalue\tlimit\tresult",
        "tumor\tQ30 %\t97.000\t>= 85\tPASS",
        "tumor\tmean coverage\t88.000\t>= 200\tFAIL",
        "all\tfinal result\t\t\tFAIL",
    ]


def test_command_with_low_coverage_writes_fail_and_exits_0(tmp_path):
    write_results(tmp_path, coverage=88)
    limits = {"tumor": TUMOR_LIMITS, "normal": TUMOR_LIMITS, "pair": PAIR_LIMITS}
    thresholds = tmp_path / "thresholds.yaml"
    thresholds.write_text(yaml.safe_dump(limits))
    output = tmp_path / "qc.tsv"

    command = ["qc", "--results", str(tmp_path), "--tumor", "tumor"]
    command += ["--normal", "normal", "--thresholds", str(thresholds)]
    command += ["--output", str(output)]
    result = CliRunner().invoke(app, command)

    assert result.exit_code == 0
    assert output.read_text().splitlines()[-1] == "all\tfinal result\t\t\tFAIL"
