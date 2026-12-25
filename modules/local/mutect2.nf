// Find candidate somatic variants by comparing tumor and normal
process MUTECT2 {
    tag "${tumor}_vs_${normal}"
    container 'community.wave.seqera.io/library/gatk4-lite:4.7.0.0--79918b8b2632f4b1'
    publishDir "${params.outdir}/mutect2", mode: 'copy', pattern: '*.raw.vcf.gz*'
    cpus 4
    memory 8.GB

    input:
    tuple val(patient), val(tumor), path(tumor_bam), path(tumor_bai), val(normal), path(normal_bam), path(normal_bai)
    tuple path(fasta), path(fai), path(dict)
    path targets
    tuple path(gnomad), path(gnomad_index)
    tuple path(pon), path(pon_index)

    output:
    tuple val(patient), path("*.raw.vcf.gz"), path("*.raw.vcf.gz.tbi"), path("*.raw.vcf.gz.stats"), path("*.f1r2.tar.gz"), emit: calls

    script:
    def prefix = "${tumor}_vs_${normal}"
    """
    gatk --java-options "-Xmx6g" Mutect2 \\
        -R ${fasta} \\
        -I ${tumor_bam} \\
        -I ${normal_bam} \\
        -normal ${normal} \\
        -L ${targets} \\
        --interval-padding 100 \\
        --germline-resource ${gnomad} \\
        --panel-of-normals ${pon} \\
        --f1r2-tar-gz ${prefix}.f1r2.tar.gz \\
        --native-pair-hmm-threads ${task.cpus} \\
        -O ${prefix}.raw.vcf.gz \\
        --tmp-dir .
    """
}