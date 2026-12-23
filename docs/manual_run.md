# Manual run on chr1

## Step 1: BAM to FASTQ

- **Goal:** convert the chr1 BAM files back to paired FASTQ files, so that the reads can be processed from the start.
- **Tool and version:** samtools 1.24 (`collate` and `fastq`)
- **Input:** `data/chr1/HCC1395_wes.tumor.chr1.bam`, `data/chr1/HCC1395_wes.normal.chr1.bam`
- **Output:** `data/fastq/{tumor,normal}_R1.fastq.gz`, `data/fastq/{tumor,normal}_R2.fastq.gz`
- **Result:** 11,317,072 read pairs for tumor and 14,209,541 for normal. Unpaired reads are not used.

## Step 2: Read QC and trimming

- **Goal:** measure the read quality, trim adapters and remove low-quality reads.
- **Tool and version:** fastp 1.1.0
- **Input:** the FASTQ files from step 1
- **Output:** `data/trimmed/{tumor,normal}_R1.fastq.gz`, `data/trimmed/{tumor,normal}_R2.fastq.gz`, and the reports `results/phase2/fastp/{tumor,normal}.fastp.{json,html}`
- **Result:** see the table. Total reads count R1 and R2 separately.

| Metric | Tumor | Normal |
| --- | --- | --- |
| Total reads before filtering | 22,634,144 | 28,419,082 |
| Total reads after filtering | 22,414,248 | 28,240,382 |
| Q30 before filtering | 97.74% | 97.62% |
| Mean read length before filtering (R1 / R2) | 109 bp / 100 bp | 108 bp / 98 bp |
| Duplication rate | 7.80% | 5.52% |

Comparison with the BfArM thresholds:

| Metric | Threshold | Tumor | Normal |
| --- | --- | --- | --- |
| Bases with Q30 or higher | at least 85% | 97.74%, met | 97.62%, met |
| Mean read length (R1 / R2) | at least 70 bp | 109 bp / 100 bp, met | 108 bp / 98 bp, met |

Coverage is not checked yet.
