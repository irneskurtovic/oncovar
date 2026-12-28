"""Compare sequencing quality with fixed thresholds."""

import csv
import gzip
import json
from pathlib import Path


def read_q30_percent(fastp_json: Path) -> float:
    """Return the percentage of raw bases with quality 30 or higher."""
    report = json.loads(fastp_json.read_text())
    raw = report["summary"]["before_filtering"]
    if raw["total_bases"] == 0:
        raise ValueError(f"No bases in {fastp_json}")
    return raw["q30_bases"] / raw["total_bases"] * 100


def read_mean_read_length(fastp_json: Path) -> float:
    """Return the mean length of the raw reads."""
    report = json.loads(fastp_json.read_text())
    raw = report["summary"]["before_filtering"]
    return raw["total_bases"] / raw["total_reads"]


def read_mean_coverage(summary_file: Path) -> float:
    """Return the mean coverage of all target regions."""
    with open(summary_file) as file:
        for row in csv.DictReader(file, delimiter="\t"):
            if row["chrom"] == "total_region":
                return float(row["mean"])
    raise ValueError(f"No total_region row in {summary_file}")


def read_regions_percent(regions_file: Path, coverage: float) -> float:
    """Return the percentage of target regions with at least this mean coverage."""
    total = 0
    enough = 0
    with gzip.open(regions_file, "rt") as file:
        for line in file:
            region_mean = float(line.split("\t")[-1])
            total += 1
            if region_mean >= coverage:
                enough += 1
    if total == 0:
        raise ValueError(f"No regions in {regions_file}")
    return enough / total * 100


def read_contamination_percent(contamination_table: Path, sample: str) -> float:
    """Return the percentage of tumor reads that come from another person."""
    with open(contamination_table) as file:
        for row in csv.DictReader(file, delimiter="\t"):
            if row["sample"] == sample:
                # GATK writes contamination 0 and error 1 if it could not measure it.
                if float(row["error"]) >= 1:
                    raise ValueError(
                        f"Contamination of {sample} not measured in {contamination_table}"
                    )
                return float(row["contamination"]) * 100
    raise ValueError(f"No row for {sample} in {contamination_table}")


def read_concordance(pairs_file: Path, tumor: str, normal: str) -> float:
    """Return how well the genotypes of the tumor and the normal agree (0 to 1)."""
    with open(pairs_file) as file:
        for row in csv.DictReader(file, delimiter="\t"):
            if {row["#sample_a"], row["sample_b"]} == {tumor, normal}:
                return float(row["concordance"])
    raise ValueError(f"No row for {tumor} and {normal} in {pairs_file}")


def check_minimum(value: float, limit: float, fail_below: float | None = None) -> str:
    """Return PASS if value >= limit, WARN if value >= fail_below, otherwise FAIL."""
    if value >= limit:
        return "PASS"
    if fail_below is not None and value >= fail_below:
        return "WARN"
    return "FAIL"


def check_maximum(value: float, limit: float, fail_from: float | None = None) -> str:
    """Return PASS if value <= limit, WARN if value < fail_from, otherwise FAIL."""
    if value <= limit:
        return "PASS"
    if fail_from is not None and value < fail_from:
        return "WARN"
    return "FAIL"


def check_sample(results: Path, sample: str, limits: dict[str, float]) -> list[tuple]:
    """Run the four checks of one sample.

    Return rows: sample, check, value, limit, result.
    """
    fastp_json = results / f"fastp/{sample}.fastp.json"
    summary = results / f"coverage/{sample}.mosdepth.summary.txt"
    regions = results / f"coverage/{sample}.regions.bed.gz"
    depth = limits["region_coverage"]

    values = [
        ("Q30 %", read_q30_percent(fastp_json), limits["q30_percent"]),
        ("read length", read_mean_read_length(fastp_json), limits["mean_read_length"]),
        ("mean coverage", read_mean_coverage(summary), limits["mean_coverage"]),
        (
            f"regions {depth}x %",
            read_regions_percent(regions, depth),
            limits["regions_percent"],
        ),
    ]
    return [
        (sample, name, value, f">= {limit}", check_minimum(value, limit))
        for name, value, limit in values
    ]


def check_pair(
    results: Path, tumor: str, normal: str, limits: dict[str, float]
) -> list[tuple]:
    """Run the two checks that need both samples."""
    pair = f"{tumor}_vs_{normal}"
    table = results / f"mutect2/{pair}.contamination.table"
    contamination = read_contamination_percent(table, tumor)
    max_contamination = limits["contamination_percent"]
    min_concordance = limits["concordance"]
    concordance = read_concordance(
        results / "somalier/somalier.pairs.tsv", tumor, normal
    )

    contamination_result = check_maximum(
        contamination, max_contamination, limits["contamination_percent_fail"]
    )
    concordance_result = check_minimum(
        concordance, min_concordance, limits["concordance_fail"]
    )
    return [
        (
            pair,
            "contamination %",
            contamination,
            f"<= {max_contamination}",
            contamination_result,
        ),
        (
            pair,
            "concordance",
            concordance,
            f">= {min_concordance}",
            concordance_result,
        ),
    ]


def final_result(rows: list[tuple]) -> str:
    """Return the worst result of all checks."""
    results = [row[4] for row in rows]
    for result in ["FAIL", "WARN"]:
        if result in results:
            return result
    return "PASS"


def write_table(rows: list[tuple], output: Path) -> None:
    """Write all checks and the final result to a tab-separated file."""
    with open(output, "w", newline="") as file:
        writer = csv.writer(file, delimiter="\t", lineterminator="\n")
        writer.writerow(["sample", "check", "value", "limit", "result"])
        for sample, name, value, limit, result in rows:
            writer.writerow([sample, name, f"{value:.3f}", limit, result])
        writer.writerow(["all", "final result", "", "", final_result(rows)])
