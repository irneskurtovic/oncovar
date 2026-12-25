#!/usr/bin/env nextflow

include { FASTP } from './modules/local/fastp'
include { BWAMEM2 } from './modules/local/bwamem2'
include { MARKDUPLICATES } from './modules/local/markduplicates'

workflow {
    reads = channel.fromPath(params.input)
        .splitCsv(header: true)
        .map { row -> tuple(row.sample, file(row.fastq_1), file(row.fastq_2)) }

    fasta = file(params.fasta)
    index = files("${params.fasta}.*")

    FASTP(reads)
    BWAMEM2(FASTP.out.reads, fasta, index)
    MARKDUPLICATES(BWAMEM2.out.bam)
}