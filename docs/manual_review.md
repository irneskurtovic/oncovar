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
