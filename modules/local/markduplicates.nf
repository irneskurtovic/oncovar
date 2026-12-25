// Mark reads that are copies of the same DNA fragment
process MARKDUPLICATES {
    tag "${sample}"
    container 'community.wave.seqera.io/library/gatk4-lite:4.7.0.0--79918b8b2632f4b1'
    publishDir "${params.outdir}/markduplicates", mode: 'copy', pattern: '*.metrics.txt'
    cpus 2
    memory 8.GB

    input:
    tuple val(sample), path(bam), path(bai)

    output:
    tuple val(sample), path("${sample}.markdup.bam"), path("${sample}.markdup.bai"), emit: bam
    path "${sample}.metrics.txt", emit: metrics

    script:
    """
    gatk --java-options "-Xmx6g" MarkDuplicates \\
        -I ${bam} \\
        -O ${sample}.markdup.bam \\
        -M ${sample}.metrics.txt \\
        --CREATE_INDEX true \\
        --TMP_DIR .
    """
}