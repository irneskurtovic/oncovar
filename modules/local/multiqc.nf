// Collect all quality reports in one HTML page
process MULTIQC {
    container 'community.wave.seqera.io/library/multiqc:1.35--c17fb751507e9dfc'
    publishDir "${params.outdir}/multiqc", mode: 'copy'
    cpus 1
    memory 2.GB

    input:
    path reports

    output:
    path "multiqc_report.html", emit: report
    path "multiqc_data", emit: data

    script:
    """
    multiqc .
    """
}