// Read the genotype of one sample at common variant sites
process SOMALIER_EXTRACT {
    tag "${sample}"
    container 'community.wave.seqera.io/library/somalier:0.3.6--127e0e29751f4940'
    cpus 1
    memory 2.GB

    input:
    tuple val(sample), path(bam), path(bai)
    tuple path(fasta), path(fai), path(dict)
    tuple path(sites), path(sites_index)

    output:
    path "${sample}.somalier", emit: extract

    script:
    """
    somalier extract \\
        --sites ${sites} \\
        --fasta ${fasta} \\
        ${bam}
    """
}