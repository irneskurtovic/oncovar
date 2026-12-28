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
| Regions with mean coverage >= 30x | not used | 93.4% |
| Regions with mean coverage >= 100x | 26.8% | not used |

The BfArM limit of 80% applies to regions, not to single bases. The percentages of bases must not be compared with it.

## QC decision

| Metric | Tumor threshold | Tumor result | Normal threshold | Normal result |
| --- | --- | --- | --- | --- |
| Mean coverage | at least 200x | 88.04x, **FAIL** | at least 100x | 114.58x, PASS |
| Target regions with enough mean coverage | at least 80% at >= 100x | 26.8%, **FAIL** | at least 80% at >= 30x | 93.4%, PASS |
| Bases with Q30 or higher | at least 85% | 97.74%, PASS | at least 85% | 97.62%, PASS |
| Mean read length (R1 / R2) | at least 70 bp | 109 bp / 100 bp, PASS | at least 70 bp | 108 bp / 98 bp, PASS |
| **Decision** | | **FAIL** | | **PASS** |

The thresholds are the BfArM values for tumor-normal exomes. They were not changed.
The analysis continues for training only.
The result is provisional, because general exome regions were used instead of the capture kit regions.

## Step 6: Base quality recalibration

- **Goal:** correct systematic errors in the base quality scores, because the variant caller uses these scores.
- **Tool and version:** GATK 4.7.0.0 (`BaseRecalibrator` and `ApplyBQSR`)
- **Input:** `data/bam/{tumor,normal}.markdup.bam`, the reference `data/ref/chr1.fa` and the known sites `data/ref/dbsnp.chr1.vcf.gz` (dbSNP 146) and `data/ref/mills.chr1.vcf.gz` (Mills indels), chr1 only
- **Output:** `data/bam/{tumor,normal}.recal.bam` and the tables `results/phase2/bqsr/{tumor,normal}.table`
- **Result:** the reported quality was slightly too high in both samples.

| Average base quality | Tumor | Normal |
| --- | --- | --- |
| Reported | 32.8 | 32.5 |
| Measured | 32 | 31 |

## Step 7: Variant calling

- **Goal:** find candidate somatic variants by comparing the tumor with the matched normal.
- **Tool and version:** GATK Mutect2 4.7.0.0, tumor-normal mode
- **Input:** `data/bam/{tumor,normal}.recal.bam`, the reference `data/ref/chr1.fa`, the regions `data/ref/exome_chr1.bed` with 100 bp padding, and the resources `data/ref/gnomad.chr1.vcf.gz` (af-only gnomAD) and `data/ref/pon.chr1.vcf.gz` (1000 Genomes panel of normals), chr1 only
- **Output:** `results/phase2/mutect2/raw.vcf.gz` and `results/phase2/mutect2/f1r2.tar.gz` (read orientation counts for step 8)
- **Result:** 805 raw candidates. All three variants from the [manual review](manual_review.md) were found.

| Variant | Tumor AD (reference, alternate) |
| --- | --- |
| chr1:1049980 | 0, 78 |
| chr1:1574734 | 0, 33 |
| chr1:12001578 | 54, 7 |

## Step 8: Filtering and normalization

- **Goal:** remove likely artifacts and germline variants, and write each variant in a standard form.
- **Tool and version:** GATK 4.7.0.0 (`LearnReadOrientationModel`, `GetPileupSummaries`, `CalculateContamination` and `FilterMutectCalls`), then bcftools 1.23.1 (`norm` and `view`)
- **Input:** `raw.vcf.gz` and `f1r2.tar.gz` from step 7, the common variants `data/ref/common.chr1.vcf.gz` (see [data.md](data.md#derived-files)), the pileup tables `results/phase2/mutect2/{tumor,normal}.pileups.table` made from them, and the reference `data/ref/chr1.fa`
- **Output:** `results/phase2/mutect2/filtered.vcf.gz`, `norm.vcf.gz` (all variants, normalized) and `pass.vcf.gz` (PASS variants only)
- **Result:** 212 PASS variants. The estimated contamination is 0.05%.

| Most common filter reasons | Variants |
| --- | --- |
| `normal_artifact` | 449 |
| `weak_evidence` | 351 |
| `strand_bias` | 211 |

One variant can have several filter reasons.
The reasons are counted after normalization, which splits the 805 candidates into 888 records with one alternate allele each.

## Step 9: Comparison with the truth set

- **Goal:** measure how many true variants were found and how many calls are false.
- **Tool and version:** bcftools 1.23.1 (`norm`, `view` and `isec`)
- **Input:** `results/phase2/mutect2/pass.vcf.gz` from step 8, the SEQC2 truth set v1.2.1, the regions `data/ref/exome_chr1.bed` and the SEQC2 high-confidence regions v1.2
- **Output:** `results/phase2/benchmark/calls.vcf.gz`, `truth.vcf.gz` and the comparison in `isec/`
- **Result:** 142 of 152 truth set variants were found.

| Type | Found | Missed | False | Recall (95% CI) | Precision |
| --- | --- | --- | --- | --- | --- |
| SNV | 135 | 10 | 4 | 93.1% (87.8-96.2) | 97.1% |
| Indel | 7 | 0 | 3 | 100% (64.6-100) | 70.0% |
| Total | 142 | 10 | 7 | 93.4% (88.3-96.4) | 95.3% |

The confidence intervals use the Wilson method. The number of indels is very small, so their values are uncertain.

Only variants inside both the exome regions and the high-confidence regions are evaluated.
Of the 212 PASS variants, 65 are outside these regions and are not counted.
The other 147 give 149 calls, because two double-base variants were split into single bases.

Why 10 variants were missed:

- **5 were found by Mutect2 but removed by the filter.** Their VAF is 4-10%, calculated from the read counts (AD).
- **4 have only 0-2 supporting reads in the tumor**, counted with bcftools mpileup.
- **1 (chr1:87329086 C>T) was not called, because the normal sample has too few reads there.** bcftools mpileup counts 7 normal reads and 14 of 24 alternate tumor reads. Mutect2 counts 6 normal reads and 13 of 23 (57%), with NLOD=1.81, and the default limit is 2.2. With `--normal-lod 1.5` the variant was called, which confirms the reason. The default was not changed.

Limitations:

- The mean tumor coverage is 88x and the BfArM threshold is 200x, so the tumor sample fails this check.
- This is only chr1, and the comparison was made with bcftools, not with a dedicated benchmarking tool.
