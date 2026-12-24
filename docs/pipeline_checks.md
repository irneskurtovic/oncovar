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
