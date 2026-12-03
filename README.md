# Nanopore MetaBarcoding Pipeline

A pipeline for analyses of 16S ONT amplicon sequencing data, from FAST5 files (V09 chemistry) to taxonomic profiling using SLURM.


## Overview

This pipeline is designed to process Nanopore metabarcoding data through three main steps:

1. **Basecalling and demultiplexing** using Guppy.
2. **Read cleaning and quality control**, including read filtering and statistics.
3. **Taxonomic profiling** using EMU.

The workflow is controlled through a config script, allowing users to select which analysis steps to run and customize the main parameters.



## Pipeline structure

The complete pipeline is organized into three main scripts:

| Script | Description |
|---|---|
| `Config_Pipeline_MetaBarcoding_Nanopore_V09.sh` | Central configuration and submission of the pipeline |
| `Sample_MetaBarcodingGuppy_Template.xlsx` |Table containing the samples list and barcodes|
| `P01_Basecalling_Guppy_MetaBarcoding_Template.sh` | Basecalling, demultiplexing, sample renaming and quality control |
| `P02_Cleaning_Statistics_MetaBarcoding_Template.sh` | Read cleaning, trimming and quality statistics |
| `P03_TaxonomicProfile_EMU_MetaBarcoding_Template.sh` | Taxonomic profiling using EMU |



### Software

The scripts rely on the following tools and software:

| Software | Purpose |
|---|---|
| Guppy 6.5.7 | Nanopore basecalling and demultiplexing |
| Miniconda | Environment management |
| csvtk 0.31.0 | XLSX to CSV conversion |
| PycoQC 2.5.2 | Sequencing quality control |
| cutadapt 5.0 | Sequences cleaning |
| fastp 0.23.4 | FASTQ quality control and filtering |
| nanoq 0.10.0 | FASTQ quality control |
| porechop_ABI 0.5.0 | Adapter trimming  |
| minimap2 2.26-r1175 | Sequence alignment |
| seqkit 2.6.1 | Sequence manipulation |
| pigz | FASTQ compression |
| EMU | Taxonomic profiling |
| KronaTools 2.8.1 | Toxonomy data vizualisation |



### Data organization

The pipeline expects a project directory containing the Nanopore sequencing output (FAST5) and the analysis scripts.

Initial directory structure:

```
PROJECT/
├── Nanopore_outputRun/
│   └── RUN/
│       └── no_sample_id/
│           └── sequencing_output/
│               └── fast5/
│                   ├── FAV*.fast5
│                   └── ...
│
└── Scripts/
    ├── Sample_MetaBarcodingGuppy_RUN.xlsx
    ├── P01_Basecalling_Guppy_MetaBarcoding_Template.sh
    ├── P02_Cleaning_Statistics_MetaBarcoding_Template.sh
    ├── P03_TaxonomicProfile_EMU_MetaBarcoding_Template.sh
    └── Config_Pipeline_MetaBarcoding_Nanopore_V09.sh
```

Replace `RUN` with the actual MinKNOW run directory name.



### Sample sheet

The Excel file must be named: `Sample_MetaBarcodingGuppy_RUN.xlsx`

It contains the correspondence between barcode identifiers and sample names.

The first column is used for the original barcode identifier, and the second column for the corresponding sample name.

Sample names must:
- Start with a letter (A–Z or a–z).
- Contain no spaces.
- Contain no underscores.

Example:

| Barcode | Sample name |
|---|---|
| barcode01 | Sample-01 |
| barcode02 | Sample-02 |
| barcode03 | Sample-03 |

The sample sheet is converted to CSV during the basecalling step and used to rename the demultiplexed FASTQ files.



## Configuration

Before running the pipeline, edit the configuration variables in: `Config_Pipeline_MetaBarcoding_Nanopore_V09.sh`

The configuration script supports the following options:

| Value | Analysis |
|---|---|
| `all` | Complete pipeline |
| `guppy` | Basecalling only |
| `cleaning` | Cleaning and statistics only |
| `taxo` | Taxonomic profiling only |
| `cleaningtaxo` | Cleaning followed by taxonomic profiling |



## Running the pipeline

Once the configuration variables have been filled in, navigate to the `Scripts/` directory.

Run:

```bash
bash Config_Pipeline_MetaBarcoding_Nanopore_V09.sh
```

The scripts use SLURM job dependencies to organize the execution of the different steps.



## Expected outputs

The pipeline is designed to generate the following output directories:
- `Guppy_Basecalling/RUN/` : Guppy basecalling and demultiplexing outputs
- `RawReads_Nanopore/RUN/` : Renamed and compressed FASTQ files
- `CleanedReads_Nanopore/` : Cleaned sequencing reads
- `QC_Stats/RUN/` : Quality control reports
- `TaxonomicProfile` : Reads taxonomic assignment
- `Log/` : Analysis logs
- `Scripts/Sbatch_log/` : SLURM output and error files

