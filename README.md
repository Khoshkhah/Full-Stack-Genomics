# Full-Stack Clinical Genomics Pipeline

This repository contains a professional, end-to-end bioinformatics pipeline for clinical variant discovery. It demonstrates a "Full-Stack" approach—starting from raw, simulated sequencing reads and finishing with an annotated clinical report.

## Pipeline Architecture
The pipeline is automated using **Snakemake** and utilizes industry-standard tools used in clinical labs worldwide.

### The Workflow:
1.  **Read Simulation**: A custom Python script simulates raw **FASTQ** reads from a reference genome and "bakes in" specific mutations.
2.  **Indexing**: Prepares the reference genome for searching using **BWA Index**.
3.  **Alignment**: Maps raw reads back to the reference using **BWA MEM** to create a **SAM/BAM** file.
4.  **Processing**: Sorts and indexes the BAM file using **Samtools**.
5.  **Variant Calling**: Identifies genomic differences (mutations) using **Bcftools**.
6.  **Clinical Triage**: Cross-references discovered mutations against **GFF3** genomic annotations to identify impacted genes.

## Setup and Requirements
This project requires the following tools:
- Snakemake
- BWA
- Samtools
- Bcftools

You can install all dependencies using the provided `environment.yml` file:
```bash
conda env create -f environment.yml
conda activate variant_triage_env
```

## How to Run
To execute the entire pipeline from scratch:
```bash
snakemake --cores 1
```

## Results
The pipeline generates:
- `results/final_variants.vcf`: The raw list of discovered mutations.
- `results/clinical_report.csv`: The final annotated report showing exactly which genes were hit by the mutations.
