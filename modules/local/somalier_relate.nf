// Compare the genotypes of all samples with each other
process SOMALIER_RELATE {
    container 'community.wave.seqera.io/library/somalier:0.3.6--127e0e29751f4940'
    publishDir "${params.outdir}/somalier", mode: 'copy'
    cpus 1
    memory 2.GB

    input:
    path extracts
    tuple path(sites), path(sites_index)

    output:
    path "somalier.pairs.tsv", emit: pairs
    path "somalier.samples.tsv", emit: samples
    path "somalier.html", emit: html

    script:
    """
    somalier relate \\
        --sites ${sites} \\
        --min-depth 20 \\
        --output-prefix somalier \\
        ${extracts}
    """
}