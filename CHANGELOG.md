# Changelog

All notable changes to this project are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- Project structure, documentation and environment check
- Nextflow pipeline with a first step: read QC and trimming with fastp
- Pipeline step: alignment with bwa-mem2 and sorting with samtools
- Pipeline step: duplicate marking with GATK MarkDuplicates
- Pipeline steps: coverage with mosdepth and base quality recalibration with GATK
- Pipeline steps: somatic variant calling with GATK Mutect2 and filtering with FilterMutectCalls
- Pipeline step: variant normalization with GATK LeftAlignAndTrimVariants, which keeps the filter status of each allele
- Pipeline step: one quality report for all samples with MultiQC
- Pipeline step: identity check of the tumor and the normal with somalier
- Coverage step: mosdepth also reports the target bases at 200x or more
- Samplesheet check: the pipeline stops if a value is missing, or if a patient does not have exactly one tumor and one normal
- `oncovar qc`: checks of Q30, read length, mean coverage and covered target regions against the BfArM thresholds, and checks of contamination and tumor-normal concordance against published limits
- Coverage step: mosdepth output `regions.bed.gz` with the mean coverage of each target region
- `oncovar qc` command: runs all checks for one tumor-normal pair and writes a table with the final result

### Changed

- The samplesheet has new columns `patient` and `status` (1 = tumor, 0 = normal), as in nf-core/sarek
- Tumor and normal are paired by patient, not by the sample names `tumor` and `normal`
- PASS variants are selected after normalization, not before

### Fixed

- Manual run: the 80% limit is now compared with the percentage of target regions (tumor 26.8%, normal 93.4%), not of bases. The PASS and FAIL results do not change
