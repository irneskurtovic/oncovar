"""Compare sequencing quality with fixed thresholds."""

import csv
import gzip
import json
from pathlib import Path

import yaml


def read_q30_percent(fastp_json):
    """Return the percentage of raw bases with quality 30 or higher."""
    report = json.loads(Path(fastp_json).read_text())
    raw = report["summary"]["before_filtering"]
    return raw["q30_bases"] / raw["total_bases"] * 100


def read_mean_read_length(fastp_json):
    """Return the mean length of the raw reads."""
    report = json.loads(Path(fastp_json).read_text())
    raw = report["summary"]["before_filtering"]
    return (raw["read1_mean_length"] + raw["read2_mean_length"]) / 2


def read_mean_coverage(summary_file):
    """Return the mean coverage of all target regions."""
    with open(summary_file) as file:
        for row in csv.DictReader(file, delimiter="\t"):
            if row["chrom"] == "total_region":
                return float(row["mean"])
    raise ValueError(f"No total_region row in {summary_file}")


def read_regions_percent(regions_file, coverage):
    """Return the percentage of target regions with at least this mean coverage."""
    total = 0
    enough = 0
    with gzip.open(regions_file, "rt") as file:
        for line in file:
            region_mean = float(line.split("\t")[-1])
            total += 1
            if region_mean >= coverage:
                enough += 1
    return enough / total * 100


def check(value, minimum):
    """Return PASS if the value reaches the minimum, otherwise FAIL."""
    if value >= minimum:
        return "PASS"
    return "FAIL"


if __name__ == "__main__":
    thresholds = yaml.safe_load(Path("conf/thresholds.yaml").read_text())

    for sample in ["tumor", "normal"]:
        limits = thresholds[sample]
        fastp_json = f"results/pipeline/fastp/{sample}.fastp.json"
        summary = f"results/pipeline/coverage/{sample}.mosdepth.summary.txt"
        regions = f"results/pipeline/coverage/{sample}.regions.bed.gz"
        depth = limits["region_coverage"]

        checks = [
            ("Q30 %", read_q30_percent(fastp_json), limits["q30_percent"]),
            (
                "read length",
                read_mean_read_length(fastp_json),
                limits["mean_read_length"],
            ),
            ("mean coverage", read_mean_coverage(summary), limits["mean_coverage"]),
            (
                f"regions >= {depth}x %",
                read_regions_percent(regions, depth),
                limits["regions_percent"],
            ),
        ]

        print(sample)
        for name, value, minimum in checks:
            print(
                f"  {name:<18} {value:>7.1f}  minimum {minimum:>3}  {check(value, minimum)}"
            )
