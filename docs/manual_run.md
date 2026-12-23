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

Coverage is checked in step 5.

## Step 3: Alignment

- **Goal:** align the trimmed reads to GRCh38 chr1.
- **Tool and version:** bwa-mem2 2.2.1 (`mem`), sorted with samtools 1.22.1
- **Input:** the trimmed FASTQ files from step 2 and the reference `data/ref/chr1.fa`
- **Output:** `data/bam/{tumor,normal}.sorted.bam`
- **Result:** see the table.

| Metric | Tumor | Normal |
| --- | --- | --- |
| Primary mapped | 99.94% | 99.98% |
| Properly paired | 98.41% | 99.29% |

## Step 4: Mark duplicates

- **Goal:** mark duplicate reads, so that copies of the same DNA fragment are not counted as independent evidence.
- **Tool and version:** GATK MarkDuplicates 4.7.0.0
- **Input:** `data/bam/{tumor,normal}.sorted.bam`
- **Output:** `data/bam/{tumor,normal}.markdup.bam` and the metrics `results/phase2/markdup/{tumor,normal}.metrics.txt`
- **Result:** duplication is 43.1% for tumor and 42.4% for normal.

The downloaded tumor BAM has 42.2% marked duplicates, which agrees with our result.
fastp estimated only 7.8% for the tumor, because it compares sequences and not alignment positions.

## Step 5: Coverage

- **Goal:** measure the coverage of the exome regions on chr1, without duplicates.
- **Tool and version:** mosdepth 0.3.14
- **Input:** `data/bam/{tumor,normal}.markdup.bam` and the regions `data/ref/exome_chr1.bed` (the chr1 part of `seqc2_hg38.exome_regions.bed`)
- **Output:** `results/phase2/coverage/{tumor,normal}.*`
- **Result:** see the table.

| Metric | Tumor | Normal |
| --- | --- | --- |
| Mean coverage | 88.04x | 114.58x |
| Bases >= 30x | 89.1% | 91.8% |
| Bases >= 100x | 31.8% | 47.5% |

## QC decision

| Metric | Tumor threshold | Tumor result | Normal threshold | Normal result |
| --- | --- | --- | --- | --- |
| Mean coverage | at least 200x | 88.04x, **FAIL** | at least 100x | 114.58x, PASS |
| Target regions covered | at least 80% at >= 100x | 31.8%, **FAIL** | at least 80% at >= 30x | 91.8%, PASS |
| Bases with Q30 or higher | at least 85% | 97.74%, PASS | at least 85% | 97.62%, PASS |
| Mean read length (R1 / R2) | at least 70 bp | 109 bp / 100 bp, PASS | at least 70 bp | 108 bp / 98 bp, PASS |
| **Decision** | | **FAIL** | | **PASS** |

The thresholds are the BfArM values for tumor-normal exomes. They were not changed.
The analysis continues for training only.
The result is provisional, because general exome regions were used instead of the capture kit regions.
