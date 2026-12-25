// Write variants in a standard form and keep only PASS
process BCFTOOLS_NORM {
    tag "${patient}"
    container 'community.wave.seqera.io/library/bcftools_htslib:1.23.1--9f08ec665533d64a'
    publishDir "${params.outdir}/mutect2", mode: 'copy'
    cpus 1
    memory 2.GB

    input:
    tuple val(patient), path(vcf), path(vcf_index)
    tuple path(fasta), path(fai), path(dict)

    output:
    tuple val(patient), path("*.pass.vcf.gz"), path("*.pass.vcf.gz.tbi"), emit: vcf

    script:
    def prefix = vcf.name.replace('.filtered.vcf.gz', '')
    """
    bcftools norm -m -any -f ${fasta} ${vcf} \\
        | bcftools view -f PASS -Oz -o ${prefix}.pass.vcf.gz -
    bcftools index -t ${prefix}.pass.vcf.gz
    """
}