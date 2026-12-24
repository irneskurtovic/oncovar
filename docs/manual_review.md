# Manual review of variants

## Phase 1: three truth set variants on chr1

The variants were reviewed in IGV and counted with bcftools mpileup 1.23.1.
AD means reference reads, alternate reads.

| Position (GRCh38) | Change | Normal AD | Tumor AD | Tumor VAF |
| --- | --- | --- | --- | --- |
| chr1:1049980 | G>C | 143, 0 | 0, 56 | 100% |
| chr1:1574734 | C>T | 73, 0 | 0, 29 | 100% |
| chr1:12001578 | C>T | 64, 0 | 42, 6 | 12.5% |

All three variants are absent in the normal sample, which supports a somatic origin.
The third variant has a low VAF and only 6 supporting reads.

## Phase 2: chr1:87329086 (C>T)

This truth set variant is missing from the Mutect2 calls of the [manual run](manual_run.md).
The two tools count slightly different numbers of reads.

| Tool | Normal reads | Tumor alternate reads | Tumor VAF |
| --- | --- | --- | --- |
| bcftools mpileup 1.23.1 | 7 | 14 of 24 | 58% |
| GATK Mutect2 4.7.0.0 | 6 | 13 of 23 | 57% |

Mutect2 reports NLOD=1.81, which is below its default limit of 2.2 (`--normal-lod`).
The Mutect2 values come from a separate check with `--normal-lod 1.5`. The calls of the manual run were not changed.
