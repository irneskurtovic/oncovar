#!/usr/bin/env nextflow

// Check read quality and remove adapters and bad reads
process FASTP {
    tag "${sample}"
    container 'community.wave.seqera.io/library/fastp:1.1.0--08aa7c5662a30d57'
    publishDir "${params.outdir}/fastp", mode: 'copy', pattern: '*.{json,html}'
    cpus 4
    memory 4.GB

    input:
    tuple val(sample), path(read1), path(read2)

    output:
    tuple val(sample), path("${sample}.trimmed_R1.fastq.gz"), path("${sample}.trimmed_R2.fastq.gz"), emit: reads
    path "${sample}.fastp.json", emit: json
    path "${sample}.fastp.html", emit: html

    script:
    """
    fastp \\
        -i ${read1} -I ${read2} \\
        -o ${sample}.trimmed_R1.fastq.gz -O ${sample}.trimmed_R2.fastq.gz \\
        --detect_adapter_for_pe \\
        -w ${task.cpus} \\
        -j ${sample}.fastp.json \\
        -h ${sample}.fastp.html
    """
}

workflow {
    reads = channel.fromPath(params.input)
        .splitCsv(header: true)
        .map { row -> tuple(row.sample, file(row.fastq_1), file(row.fastq_2)) }

    FASTP(reads)
}