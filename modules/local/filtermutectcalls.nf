// Separate real variants from likely errors
process FILTERMUTECTCALLS {
    tag "${tumor}_vs_${normal}"
    container 'community.wave.seqera.io/library/gatk4-lite:4.7.0.0--79918b8b2632f4b1'
    publishDir "${params.outdir}/mutect2", mode: 'copy'
    cpus 2
    memory 8.GB

    input:
    tuple val(tumor), path(tumor_bam), path(tumor_bai), val(normal), path(normal_bam), path(normal_bai)
    tuple path(vcf), path(vcf_index), path(stats), path(f1r2)
    tuple path(fasta), path(fai), path(dict)
    tuple path(common), path(common_index)

    output:
    tuple path("*.filtered.vcf.gz"), path("*.filtered.vcf.gz.tbi"), emit: filtered
    tuple path("*.pass.vcf.gz"), path("*.pass.vcf.gz.tbi"), emit: pass
    path "*.contamination.table", emit: contamination

    script:
    def prefix = "${tumor}_vs_${normal}"
    """
    # 1. Damage from sample preparation (orientation bias)
    gatk --java-options "-Xmx6g" LearnReadOrientationModel \\
        -I ${f1r2} -O orientation.tar.gz

    # 2. DNA from another person (contamination)
    gatk --java-options "-Xmx6g" GetPileupSummaries \\
        -I ${tumor_bam} -V ${common} -L ${common} -O tumor.pileups.table
    gatk --java-options "-Xmx6g" GetPileupSummaries \\
        -I ${normal_bam} -V ${common} -L ${common} -O normal.pileups.table
    gatk --java-options "-Xmx6g" CalculateContamination \\
        -I tumor.pileups.table -matched normal.pileups.table \\
        --tumor-segmentation segments.table -O ${prefix}.contamination.table

    # 3. Decide for every variant: PASS or the reason why not
    gatk --java-options "-Xmx6g" FilterMutectCalls \\
        -R ${fasta} -V ${vcf} \\
        --contamination-table ${prefix}.contamination.table \\
        --tumor-segmentation segments.table \\
        --orientation-bias-artifact-priors orientation.tar.gz \\
        -O ${prefix}.filtered.vcf.gz

    # 4. Keep only the variants with PASS
    gatk --java-options "-Xmx6g" SelectVariants \\
        -V ${prefix}.filtered.vcf.gz --exclude-filtered -O ${prefix}.pass.vcf.gz
    """
}