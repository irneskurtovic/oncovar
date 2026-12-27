# Pipeline checks

Each pipeline step is compared with the [manual run](manual_run.md) from phase 2, on chr1.

| Step | Metric | Sample | Manual run | Pipeline | Comparison |
| --- | --- | --- | --- | --- | --- |
| fastp | Reads after filtering | Tumor | 22,414,248 | 22,414,248 | identical |
| fastp | Reads after filtering | Normal | 28,240,382 | 28,240,382 | identical |
| bwa-mem2 | Primary mapped | Tumor | 22,400,939 (99.94%) | 22,400,939 (99.94%) | identical |
| bwa-mem2 | Primary mapped | Normal | 28,234,684 (99.98%) | 28,234,684 (99.98%) | identical |
| bwa-mem2 | Properly paired | Tumor | 22,058,452 (98.41%) | 22,058,452 (98.41%) | identical |
| bwa-mem2 | Properly paired | Normal | 28,040,100 (99.29%) | 28,040,100 (99.29%) | identical |
| MarkDuplicates | Duplicate read pairs | Tumor | 4,818,837 of 11,193,849 (43.1%) | 4,818,837 of 11,193,849 (43.1%) | identical |
| MarkDuplicates | Duplicate read pairs | Normal | 5,990,140 of 14,114,504 (42.4%) | 5,990,140 of 14,114,504 (42.4%) | identical |
| mosdepth | Mean target coverage | Tumor | 88.04x | 88.04x | identical |
| mosdepth | Mean target coverage | Normal | 114.58x | 114.58x | identical |
| mosdepth | Target bases >= 200x | Tumor | not measured | 5.6% | new value |
| mosdepth | Target bases >= 200x | Normal | not measured | 12.7% | new value |
| BQSR | Reported to measured quality | Tumor | 32.79 to 32 | 32.79 to 32 | identical |
| BQSR | Reported to measured quality | Normal | 32.47 to 31 | 32.47 to 31 | identical |
| BQSR | Bases used | Tumor | 1,144,002,871 | 1,144,002,871 | identical |
| BQSR | Bases used | Normal | 1,434,133,626 | 1,434,133,626 | identical |
| somalier | Concordance | Tumor and normal | not measured | 1.000 | new value |
| somalier | Sites compared (n) | Tumor and normal | not measured | 1,488 | new value |

For MarkDuplicates, the percentage is the GATK value `PERCENT_DUPLICATION`, which also includes unpaired reads.
