#!/usr/bin/env nextflow

include { FASTP } from './modules/local/fastp'
include { BWAMEM2 } from './modules/local/bwamem2'
include { MARKDUPLICATES } from './modules/local/markduplicates'
include { MOSDEPTH } from './modules/local/mosdepth'
include { BQSR } from './modules/local/bqsr'
include { MUTECT2 } from './modules/local/mutect2'
include { FILTERMUTECTCALLS } from './modules/local/filtermutectcalls'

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
    gnomad = tuple(file(params.gnomad), file("${params.gnomad}.tbi"))
    pon = tuple(file(params.pon), file("${params.pon}.tbi"))
    common = tuple(file(params.common), file("${params.common}.tbi"))

    FASTP(reads)
    BWAMEM2(FASTP.out.reads, fasta, index)
    MARKDUPLICATES(BWAMEM2.out.bam)
    MOSDEPTH(MARKDUPLICATES.out.bam, targets)
    BQSR(MARKDUPLICATES.out.bam, reference, dbsnp, mills)

    // Put the tumor and the normal of the patient together
    tumor = BQSR.out.bam.filter { sample, _bam, _bai -> sample == 'tumor' }
    normal = BQSR.out.bam.filter { sample, _bam, _bai -> sample == 'normal' }
    pair = tumor.combine(normal)

    MUTECT2(pair, reference, targets, gnomad, pon)
    FILTERMUTECTCALLS(pair, MUTECT2.out.calls, reference, common)
}