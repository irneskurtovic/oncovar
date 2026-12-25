// Correct the base quality scores
process BQSR {
    tag "${sample}"
    container 'community.wave.seqera.io/library/gatk4-lite:4.7.0.0--79918b8b2632f4b1'
    publishDir "${params.outdir}/bqsr", mode: 'copy', pattern: '*.table'
    cpus 2
    memory 8.GB

    input:
    tuple val(sample), path(bam), path(bai)
    tuple path(fasta), path(fai), path(dict)
    tuple path(dbsnp), path(dbsnp_index)
    tuple path(mills), path(mills_index)

    output:
    tuple val(sample), path("${sample}.recal.bam"), path("${sample}.recal.bai"), emit: bam
    path "${sample}.recal.table", emit: table

    script:
    """
    gatk --java-options "-Xmx6g" BaseRecalibrator \\
        -I ${bam} \\
        -R ${fasta} \\
        --known-sites ${dbsnp} \\
        --known-sites ${mills} \\
        -O ${sample}.recal.table \\
        --tmp-dir .

    gatk --java-options "-Xmx6g" ApplyBQSR \\
        -I ${bam} \\
        -R ${fasta} \\
        --bqsr-recal-file ${sample}.recal.table \\
        -O ${sample}.recal.bam \\
        --tmp-dir .
    """
}