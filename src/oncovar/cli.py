"""Command line of oncovar."""

from pathlib import Path
from typing import Annotated

import typer
import yaml

from oncovar import qc

app = typer.Typer()


@app.callback()
def main() -> None:
    """Quality control for a tumor-normal exome pipeline."""


@app.command("qc")
def run_qc(
    results: Annotated[Path, typer.Option(help="Folder with the pipeline results")],
    tumor: Annotated[str, typer.Option(help="Name of the tumor sample")],
    normal: Annotated[str, typer.Option(help="Name of the normal sample")],
    thresholds: Annotated[Path, typer.Option(help="YAML file with the limits")],
    output: Annotated[Path, typer.Option(help="Table to write")],
) -> None:
    """Compare the quality of a tumor-normal pair with fixed limits."""
    limits = yaml.safe_load(thresholds.read_text())

    rows = qc.check_sample(results, tumor, limits["tumor"])
    rows += qc.check_sample(results, normal, limits["normal"])
    rows += qc.check_pair(results, tumor, normal, limits["pair"])

    for sample, name, value, limit, result in rows:
        print(f"{sample:<16} {name:<16} {value:>8.3f}  {limit:<8} {result}")
    print(f"\nRESULT: {qc.final_result(rows)}")

    qc.write_table(rows, output)
