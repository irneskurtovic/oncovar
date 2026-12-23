# Containers with fixed versions. Load with: source dev/tools.sh
REG=community.wave.seqera.io/library
SAMTOOLS=$REG/htslib_samtools:1.24--d697cfb9dce007cd
BCFTOOLS=$REG/bcftools_htslib:1.23.1--9f08ec665533d64a
FASTP=$REG/fastp:1.1.0--08aa7c5662a30d57
MULTIQC=$REG/multiqc:1.35--c17fb751507e9dfc
BWAMEM2=$REG/bwa-mem2_htslib_samtools:db98f81f55b64113
GATK=$REG/gatk4-lite:4.7.0.0--79918b8b2632f4b1
MOSDEPTH=$REG/htslib_mosdepth_gzip:4108dd38be84e40a

# Run a tool in its container with access to the current folder
bio() {
    docker run --rm -u "$(id -u):$(id -g)" -e HOME=/tmp -v "$PWD":/work -w /work "$@"
}
