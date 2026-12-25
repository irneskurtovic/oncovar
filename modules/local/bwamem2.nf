// Align reads to the reference and sort them by position
process BWAMEM2 {
    tag "${sample}"
    container 'community.wave.seqera.io/library/bwa-mem2_htslib_samtools:db98f81f55b64113'
    publishDir "${params.outdir}/alignment", mode: 'copy', pattern: '*.flagstat.txt'
    cpus 4
    memory 8.GB

    input:
    tuple val(sample), path(read1), path(read2)
    path fasta
    path index

    output:
    tuple val(sample), path("${sample}.sorted.bam"), path("${sample}.sorted.bam.bai"), emit: bam
    path "${sample}.flagstat.txt", emit: flagstat

    script:
    """
    bwa-mem2 mem \\
        -t ${task.cpus} \\
        -K 100000000 \\
        -Y \\
        -R "@RG\\tID:${sample}\\tSM:${sample}\\tLB:${sample}\\tPL:ILLUMINA" \\
        ${fasta} ${read1} ${read2} \\
        | samtools sort -@ 2 -o ${sample}.sorted.bam -

    samtools index ${sample}.sorted.bam
    samtools flagstat ${sample}.sorted.bam > ${sample}.flagstat.txt
    """
}
