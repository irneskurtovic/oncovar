#!/usr/bin/env nextflow

include { FASTP } from './modules/local/fastp'
include { BWAMEM2 } from './modules/local/bwamem2'
include { MARKDUPLICATES } from './modules/local/markduplicates'
include { MOSDEPTH } from './modules/local/mosdepth'
include { BQSR } from './modules/local/bqsr'

workflow {
    reads = channel.fromPath(params.input)
        .splitCsv(header: true)
        .map { row -> tuple(row.sample, file(row.fastq_1), file(row.fastq_2)) }

    fasta = file(params.fasta)
    index = files("${params.fasta}.*")
    reference = tuple(fasta, file("${params.fasta}.fai"), file(params.dict))
    targets = file(params.targets)
    dbsnp = tuple(file(params.dbsnp), file("${params.dbsnp}.tbi"))
    mills = tuple(file(params.mills), file("${params.mills}.tbi"))

    FASTP(reads)
    BWAMEM2(FASTP.out.reads, fasta, index)
    MARKDUPLICATES(BWAMEM2.out.bam)
    MOSDEPTH(MARKDUPLICATES.out.bam, targets)
    BQSR(MARKDUPLICATES.out.bam, reference, dbsnp, mills)
}