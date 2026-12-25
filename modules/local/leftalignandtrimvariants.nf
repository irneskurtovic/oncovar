// Write variants in a standard form, one allele per line, and keep only PASS
process LEFTALIGNANDTRIMVARIANTS {
    tag "${patient}"
    container 'community.wave.seqera.io/library/gatk4-lite:4.7.0.0--79918b8b2632f4b1'
    publishDir "${params.outdir}/mutect2", mode: 'copy'
    cpus 1
    memory 4.GB

    input:
    tuple val(patient), path(vcf), path(vcf_index)
    tuple path(fasta), path(fai), path(dict)

    output:
    tuple val(patient), path("*.pass.vcf.gz"), path("*.pass.vcf.gz.tbi"), emit: vcf

    script:
    def prefix = vcf.name.replace('.filtered.vcf.gz', '')
    """
    # The split keeps the filter decision of each allele (AS_FilterStatus)
    gatk --java-options "-Xmx3g" LeftAlignAndTrimVariants \\
        -R ${fasta} \\
        -V ${vcf} \\
        --split-multi-allelics \\
        -O normalized.vcf.gz

    gatk --java-options "-Xmx3g" SelectVariants \\
        -V normalized.vcf.gz \\
        --exclude-filtered \\
        -O ${prefix}.pass.vcf.gz
    """
}
