#!/bin/bash
# Download the HCC1395 chr1 exome pair, reference and truth set.
set -euo pipefail

BASE="https://storage.googleapis.com/deepvariant/deepsomatic-case-studies"
OUT="data/chr1"
mkdir -p "$OUT"

for file in \
    GCA_000001405.15_GRCh38_no_alt_analysis_set.chr1.fna \
    GCA_000001405.15_GRCh38_no_alt_analysis_set.chr1.fna.fai \
    HCC1395_wes.normal.chr1.bam \
    HCC1395_wes.normal.chr1.bam.bai \
    HCC1395_wes.tumor.chr1.bam \
    HCC1395_wes.tumor.chr1.bam.bai
do
    wget -c -P "$OUT" "$BASE/deepsomatic-chr1-case-studies/$file"
done

for file in \
    High-Confidence_Regions_v1.2.bed \
    high-confidence_sINDEL_sSNV_in_HC_regions_v1.2.1.merged.vcf.gz \
    high-confidence_sINDEL_sSNV_in_HC_regions_v1.2.1.merged.vcf.gz.tbi \
    seqc2_hg38.exome_regions.bed
do
    wget -c -P "$OUT" "$BASE/SEQC2-S1395-truth/$file"
done

(cd "$OUT" && md5sum * > ../chr1.md5)
echo "Done. Checksums are in data/chr1.md5"
