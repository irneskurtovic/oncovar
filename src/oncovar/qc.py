"""Compare sequencing quality with fixed thresholds."""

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


def check(value, minimum):
    """Return PASS if the value reaches the minimum, otherwise FAIL."""
    if value >= minimum:
        return "PASS"
    return "FAIL"


if __name__ == "__main__":
    thresholds = yaml.safe_load(Path("conf/thresholds.yaml").read_text())

    for sample in ["tumor", "normal"]:
        fastp_json = f"results/pipeline/fastp/{sample}.fastp.json"

        q30 = read_q30_percent(fastp_json)
        minimum = thresholds[sample]["q30_percent"]
        print(f"{sample}: Q30 {q30:.1f} %, minimum {minimum} %, {check(q30, minimum)}")

        length = read_mean_read_length(fastp_json)
        minimum = thresholds[sample]["mean_read_length"]
        print(
            f"{sample}: read length {length:.0f}, minimum {minimum}, {check(length, minimum)}"
        )
