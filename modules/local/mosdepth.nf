// Measure how many reads cover the target regions
process MOSDEPTH {
    tag "${sample}"
    container 'community.wave.seqera.io/library/htslib_mosdepth_gzip:4108dd38be84e40a'
    publishDir "${params.outdir}/coverage", mode: 'copy'
    cpus 4
    memory 4.GB

    input:
    tuple val(sample), path(bam), path(bai)
    path targets

    output:
    path "${sample}.mosdepth.summary.txt", emit: summary
    path "${sample}.thresholds.bed.gz", emit: thresholds
    path "${sample}.regions.bed.gz", emit: regions
    script:
    """
    mosdepth \\
        --threads ${task.cpus} \\
        --no-per-base \\
        --by ${targets} \\
        --thresholds 30,100,200 \\
        ${sample} ${bam}
    """
}