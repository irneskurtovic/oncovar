# Data

Every downloaded file is listed here with its source, version and MD5 checksum.
Data files are stored in `data/` and are not tracked by Git.

| File | Description | Source | Version | MD5 |
| --- | --- | --- | --- | --- |
| `GCA_000001405.15_GRCh38_no_alt_analysis_set.chr1.fna` | GRCh38 reference sequence, chr1 | <https://storage.googleapis.com/deepvariant/deepsomatic-case-studies/deepsomatic-chr1-case-studies/GCA_000001405.15_GRCh38_no_alt_analysis_set.chr1.fna> | GCA_000001405.15 | `e892a2572ec78b5939c16b07f27cd73b` |
| `GCA_000001405.15_GRCh38_no_alt_analysis_set.chr1.fna.fai` | Index of the reference sequence | <https://storage.googleapis.com/deepvariant/deepsomatic-case-studies/deepsomatic-chr1-case-studies/GCA_000001405.15_GRCh38_no_alt_analysis_set.chr1.fna.fai> | GCA_000001405.15 | `4e36ad8eff13365b3f3152c9e0cf113c` |
| `HCC1395_wes.normal.chr1.bam` | Normal exome reads (HCC1395BL), chr1 | <https://storage.googleapis.com/deepvariant/deepsomatic-case-studies/deepsomatic-chr1-case-studies/HCC1395_wes.normal.chr1.bam> | not stated | `f12ca137065347d6a1dfee5ded973b6c` |
| `HCC1395_wes.normal.chr1.bam.bai` | Index of the normal BAM | <https://storage.googleapis.com/deepvariant/deepsomatic-case-studies/deepsomatic-chr1-case-studies/HCC1395_wes.normal.chr1.bam.bai> | not stated | `1fed6a1e9cf9647c6a5cbcbce0c44f44` |
| `HCC1395_wes.tumor.chr1.bam` | Tumor exome reads (HCC1395), chr1 | <https://storage.googleapis.com/deepvariant/deepsomatic-case-studies/deepsomatic-chr1-case-studies/HCC1395_wes.tumor.chr1.bam> | not stated | `a4f4b6856e601c249be846f635e807ca` |
| `HCC1395_wes.tumor.chr1.bam.bai` | Index of the tumor BAM | <https://storage.googleapis.com/deepvariant/deepsomatic-case-studies/deepsomatic-chr1-case-studies/HCC1395_wes.tumor.chr1.bam.bai> | not stated | `25fdfc3bef14319d6f874213e274103f` |
| `High-Confidence_Regions_v1.2.bed` | SEQC2 high-confidence regions | <https://storage.googleapis.com/deepvariant/deepsomatic-case-studies/SEQC2-S1395-truth/High-Confidence_Regions_v1.2.bed> | v1.2 | `0ddc924c5031f0276b7703141526b04d` |
| `high-confidence_sINDEL_sSNV_in_HC_regions_v1.2.1.merged.vcf.gz` | SEQC2 truth set: somatic SNVs and indels in high-confidence regions | <https://storage.googleapis.com/deepvariant/deepsomatic-case-studies/SEQC2-S1395-truth/high-confidence_sINDEL_sSNV_in_HC_regions_v1.2.1.merged.vcf.gz> | v1.2.1 | `05635d0ee91846baef9937c1d0ae477e` |
| `high-confidence_sINDEL_sSNV_in_HC_regions_v1.2.1.merged.vcf.gz.tbi` | Index of the truth set VCF | <https://storage.googleapis.com/deepvariant/deepsomatic-case-studies/SEQC2-S1395-truth/high-confidence_sINDEL_sSNV_in_HC_regions_v1.2.1.merged.vcf.gz.tbi> | v1.2.1 | `7faf0ecc069b0983ff25791356899eeb` |
| `seqc2_hg38.exome_regions.bed` | SEQC2 exome regions, hg38 | <https://storage.googleapis.com/deepvariant/deepsomatic-case-studies/SEQC2-S1395-truth/seqc2_hg38.exome_regions.bed> | not stated | `435ef6141afc625085498e4d66707443` |
| `sites.hg38.vcf.gz` | Common variant sites for somalier, GRCh38 | <https://github.com/brentp/somalier/files/3412456/sites.hg38.vcf.gz>, from the "sites files" section of the [somalier releases page](https://github.com/brentp/somalier/releases) | not stated | `aba14164be7c2c2ed7458277374bb95c` |
| `dbsnp.chr1.vcf.gz` | dbSNP known variants, chr1 | <https://ngi-igenomes.s3.eu-west-1.amazonaws.com/igenomes/Homo_sapiens/GATK/GRCh38/Annotation/GATKBundle/dbsnp_146.hg38.vcf.gz> | 146 | `d1db187ba8636888b3d9a3748e6cfa2c` |
| `mills.chr1.vcf.gz` | Mills and 1000 Genomes known indels, chr1 | <https://ngi-igenomes.s3.eu-west-1.amazonaws.com/igenomes/Homo_sapiens/GATK/GRCh38/Annotation/GATKBundle/Mills_and_1000G_gold_standard.indels.hg38.vcf.gz> | not stated | `3b4e9f852ab8a274c8c8ba277f53381e` |
| `gnomad.chr1.vcf.gz` | gnomAD germline allele frequencies (af-only), chr1 | <https://ngi-igenomes.s3.eu-west-1.amazonaws.com/igenomes/Homo_sapiens/GATK/GRCh38/Annotation/GATKBundle/af-only-gnomad.hg38.vcf.gz> | not stated | `9eb9f54b20ac9f9e23ab4e016c3060b5` |
| `pon.chr1.vcf.gz` | 1000 Genomes panel of normals, chr1 | <https://ngi-igenomes.s3.eu-west-1.amazonaws.com/igenomes/Homo_sapiens/GATK/GRCh38/Annotation/GATKBundle/1000g_pon.hg38.vcf.gz> | not stated | `1a86b484719b1af76f746dd7f4c4db92` |

For the last four files, only chr1 was extracted from the source with bcftools 1.23.1 (`view -r chr1`).
Their MD5 values belong to the local chr1 files, not to the full source files.
A new extraction gives a different MD5, because bcftools writes the date into the file header.

## Derived files

`data/ref/common.chr1.vcf.gz` is not a download. It was made from `gnomad.chr1.vcf.gz` with bcftools 1.23.1 and is used to estimate contamination.
It keeps SNVs in the exome regions with one alternate allele and an allele frequency between 1% and 20% (17,817 variants):

```bash
bcftools view -v snps -m2 -M2 -i 'INFO/AF>0.01 && INFO/AF<0.2' \
    -T data/ref/exome_chr1.bed -Oz -o data/ref/common.chr1.vcf.gz data/ref/gnomad.chr1.vcf.gz
```

`data/ref/somalier_sites.chr1.vcf.gz` is not a download. It was made from `sites.hg38.vcf.gz` with bcftools 1.23.1 and is used by somalier to compare samples.
It keeps only the sites on chr1 (1,727 of 17,766 sites):

```bash
bcftools view -t chr1 data/ref/sites.hg38.vcf.gz -Oz -o data/ref/somalier_sites.chr1.vcf.gz
```
