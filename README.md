# OncoVar

A Nextflow pipeline for somatic variant analysis of matched tumor-normal exomes, modelled on clinical laboratory practice.

> **Status:** work in progress. Phase 3 of 6, no runnable release yet.
>
> **Research and education only.** The data come from public cell lines, not from patients. Not for diagnostic use.

## Goal

OncoVar takes raw sequencing reads from a tumor and a matched normal sample, and aims to produce:

1. a quality control decision (PASS / WARN / FAIL) against published thresholds,
2. somatic variants, copy number changes and microsatellite status,
3. a validation report measured against a reference truth set,
4. a short, structured molecular report.

## Planned workflow

```mermaid
flowchart TD
    A[Tumor and normal FASTQ] --> B[Read processing]
    B --> C{Quality control}
    C --> D[Somatic variants]
    C --> E[Copy number]
    C --> F[MSI]
    D --> G[Validation against truth set]
    D --> H[Interpretation]
    E --> H
    F --> H
    H --> I[Molecular report]
```

## Data

The pipeline is developed on the SEQC2 reference pair HCC1395 (tumor) and HCC1395BL (normal), described in [Fang et al., 2021](https://link.springer.com/article/10.1038/s41587-021-00993-6). Sources and checksums are recorded in [docs/data.md](docs/data.md).

## Roadmap

- [x] Phase 1: environment, data and reference results
- [x] Phase 2: manual analysis of chromosome 1
- [ ] Phase 3: Nextflow pipeline, containers and automated QC (in progress)
- [ ] Phase 4: whole exome run and analytical validation
- [ ] Phase 5: biomarkers and molecular report
- [ ] Phase 6: documentation, independent sample and v1.0.0

First result (manual run, chr1 only): 142 of 152 truth set variants found (recall 93.4%), precision 95.3%. The tumor sample fails the coverage threshold, see [step 9](docs/manual_run.md#step-9-comparison-with-the-truth-set).

## Run the pipeline

The pipeline currently has ten steps:

1. read QC and trimming with fastp
2. alignment with bwa-mem2
3. duplicate marking with GATK MarkDuplicates
4. coverage of the exome regions with mosdepth
5. base quality recalibration with GATK BaseRecalibrator and ApplyBQSR
6. somatic variant calling with GATK Mutect2
7. variant filtering with GATK FilterMutectCalls, including contamination and read orientation
8. variant normalization with GATK LeftAlignAndTrimVariants, then selection of the PASS variants
9. identity check of the tumor and the normal with somalier
10. one quality report for all samples with MultiQC

The identity check uses the somalier concordance and not the relatedness, because loss of heterozygosity in the tumor lowers the relatedness.

It needs Nextflow, Docker, the chr1 FASTQ files from step 1 of the [manual run](docs/manual_run.md), and the reference files set in `nextflow.config` with their indexes.

```bash
nextflow run main.nf -c conf/laptop.config
```

The samples are listed in `assets/samplesheet_chr1.csv`, with one row per sample:

| Column | Content |
| --- | --- |
| `patient` | patient ID, the same for the tumor and the normal |
| `status` | 1 = tumor, 0 = normal, as in nf-core/sarek |
| `sample` | unique sample name |
| `fastq_1`, `fastq_2` | paths to the paired FASTQ files |

The pipeline stops with an error if a value is missing, or if a patient does not have exactly one tumor and one normal.

The reports of each step are written to `results/pipeline/`. The pipeline results are compared with the manual run in [docs/pipeline_checks.md](docs/pipeline_checks.md).

## Run the quality control

`oncovar qc` compares the results of one tumor-normal pair with the limits in `conf/thresholds.yaml`. Run the pipeline first, then:

```bash
uv run oncovar qc \
  --results results/pipeline \
  --tumor tumor \
  --normal normal \
  --thresholds conf/thresholds.yaml \
  --output results/pipeline/qc.tsv
```

It prints all checks and writes them to a tab-separated table. The last line of the table is the final result: PASS, WARN or FAIL.

## Quality control result

A sample with the result FAIL is a valid result, not a program error. The quality control writes FAIL to its table and ends normally, like the BfArM GRZ_QC_Workflow. It ends with an error only if it cannot do its work, for example if a file is missing or the contamination was not measured.

## Limitations

- The pipeline currently supports exactly one tumor and one normal per patient.
- The quality control cannot reliably detect a swap of the tumor and the normal.

## Environment

Setup and tool versions are described in [docs/environment.md](docs/environment.md).

Run the tests with `uv run pytest`.

## License

[MIT](LICENSE)
