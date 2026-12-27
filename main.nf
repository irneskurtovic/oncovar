#!/usr/bin/env nextflow

include { FASTP } from './modules/local/fastp'
include { BWAMEM2 } from './modules/local/bwamem2'
include { MARKDUPLICATES } from './modules/local/markduplicates'
include { MOSDEPTH } from './modules/local/mosdepth'
include { BQSR } from './modules/local/bqsr'
include { MUTECT2 } from './modules/local/mutect2'
include { FILTERMUTECTCALLS } from './modules/local/filtermutectcalls'
include { LEFTALIGNANDTRIMVARIANTS } from './modules/local/leftalignandtrimvariants'
include { MULTIQC } from './modules/local/multiqc'
include { SOMALIER_EXTRACT } from './modules/local/somalier_extract'
include { SOMALIER_RELATE } from './modules/local/somalier_relate'
workflow {
    rows = file(params.input).splitCsv(header: true, strip: true)

    // Stop at the start if the samplesheet is not complete
    rows.each { row ->
        if (['patient', 'status', 'sample', 'fastq_1', 'fastq_2'].any { column -> !row[column] }) {
            error("Every row in ${params.input} needs patient, status, sample, fastq_1 and fastq_2")
        }
    }
    rows.groupBy { row -> row.patient }.each { patient, samples ->
        if (samples.collect { row -> row.status }.sort() != ['0', '1']) {
            error("Patient ${patient} needs exactly one normal (status 0) and one tumor (status 1)")
        }
    }
    if (rows.collect { row -> row.sample }.unique().size() != rows.size()) {
        error("Every sample name in ${params.input} must be unique")
    }

    reads = channel.fromList(rows)
        .map { row -> tuple(row.sample, file(row.fastq_1), file(row.fastq_2)) }
    samples = channel.fromList(rows)
        .map { row -> tuple(row.sample, row.patient, row.status) }

    fasta = file(params.fasta)
    index = files("${params.fasta}.*")
    reference = tuple(fasta, file("${params.fasta}.fai"), file(params.dict))
    targets = file(params.targets)
    dbsnp = tuple(file(params.dbsnp), file("${params.dbsnp}.tbi"))
    mills = tuple(file(params.mills), file("${params.mills}.tbi"))
    gnomad = tuple(file(params.gnomad), file("${params.gnomad}.tbi"))
    pon = tuple(file(params.pon), file("${params.pon}.tbi"))
    common = tuple(file(params.common), file("${params.common}.tbi"))

    // Every sample on its own
    FASTP(reads)
    BWAMEM2(FASTP.out.reads, fasta, index)
    MARKDUPLICATES(BWAMEM2.out.bam)
    MOSDEPTH(MARKDUPLICATES.out.bam, targets)
    BQSR(MARKDUPLICATES.out.bam, reference, dbsnp, mills)

    // Pair the tumor with the normal of the same patient
    bams = BQSR.out.bam.join(samples)
    tumor = bams
        .filter { _sample, _bam, _bai, _patient, status -> status == '1' }
        .map { sample, bam, bai, patient, _status -> tuple(patient, sample, bam, bai) }
    normal = bams
        .filter { _sample, _bam, _bai, _patient, status -> status == '0' }
        .map { sample, bam, bai, patient, _status -> tuple(patient, sample, bam, bai) }
    pairs = tumor.join(normal)

    // Every patient
    MUTECT2(pairs, reference, targets, gnomad, pon)
    FILTERMUTECTCALLS(pairs.join(MUTECT2.out.calls), reference, common)
    LEFTALIGNANDTRIMVARIANTS(FILTERMUTECTCALLS.out.vcf, reference)
    // Check that the tumor and the normal are from the same person
    somalier_sites = tuple(file(params.somalier_sites), file("${params.somalier_sites}.tbi"))
    SOMALIER_EXTRACT(BQSR.out.bam, reference, somalier_sites)
    SOMALIER_RELATE(SOMALIER_EXTRACT.out.extract.collect(), somalier_sites)


    // One report for all samples
    reports = FASTP.out.json
        .mix(BWAMEM2.out.flagstat, MARKDUPLICATES.out.metrics, MOSDEPTH.out.summary, BQSR.out.table, SOMALIER_RELATE.out.pairs, SOMALIER_RELATE.out.samples)
        .collect()
    MULTIQC(reports)
}