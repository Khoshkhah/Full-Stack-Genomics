# Full-Stack Genomics Pipeline Snakefile

rule all:
    input:
        "results/clinical_report.csv"

rule simulate_data:
    """
    Step 0: Simulation.
    Generate raw reads from the reference and bake in some mutations.
    """
    input:
        ref="data/reference.fasta",
        script="scripts/simulate_reads.py"
    output:
        fastq="data/reads.fastq"
    shell:
        "python {input.script}"

rule index_reference:
    """
    Step 1: Alignment Preparation.
    BWA needs an index to search the reference quickly.
    """
    input:
        "data/reference.fasta"
    output:
        # BWA creates several files, .amb is one of them
        "data/reference.fasta.amb"
    shell:
        "bwa index {input}"

rule align_reads:
    """
    Step 2: Alignment.
    Map the raw FASTQ reads back to the reference genome.
    """
    input:
        ref="data/reference.fasta",
        fastq="data/reads.fastq",
        index="data/reference.fasta.amb"
    output:
        sam="results/aligned.sam"
    shell:
        "bwa mem {input.ref} {input.fastq} > {output.sam}"

rule process_bam:
    """
    Step 3: Post-Processing.
    Convert SAM to BAM (Binary) and Sort it by coordinate.
    """
    input:
        "results/aligned.sam"
    output:
        bam="results/aligned_sorted.bam"
    shell:
        "samtools view -S -b {input} | samtools sort -o {output.bam}"

rule index_bam:
    """
    Step 4: BAM Indexing.
    Allows software to jump to specific coordinates in the BAM instantly.
    """
    input:
        "results/aligned_sorted.bam"
    output:
        "results/aligned_sorted.bam.bai"
    shell:
        "samtools index {input}"

rule call_variants:
    """
    Step 5: Variant Calling.
    Find the differences between our reads and the reference.
    """
    input:
        ref="data/reference.fasta",
        bam="results/aligned_sorted.bam",
        bai="results/aligned_sorted.bam.bai"
    output:
        vcf="results/final_variants.vcf"
    shell:
        # mpileup calculates the math, call -mv identifies the actual mutations
        "bcftools mpileup -f {input.ref} {input.bam} | bcftools call -mv -Ov -o {output.vcf}"

rule clinical_triage:
    """
    Step 6: Clinical Triage.
    Use our previous logic to cross-reference mutations with GFF3 genes.
    """
    input:
        vcf="results/final_variants.vcf",
        gff="data/sequence.gff3",
        script="scripts/annotate_variants.py"
    output:
        report="results/clinical_report.csv"
    shell:
        "python {input.script} {input.vcf} {input.gff} {output.report}"
