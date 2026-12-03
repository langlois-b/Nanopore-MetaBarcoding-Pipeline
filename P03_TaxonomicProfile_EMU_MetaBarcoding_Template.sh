#!/bin/bash
#SBATCH -J P03_TaxoProfile                          # Job name
#SBATCH -o P03_TaxoProfile.%a.%A.out                # File to which stdout will be written
#SBATCH -e P03_TaxoProfile.%a.%A.err                # File to which stderr will be written
#SBATCH -p court                                    # Partition
#SBATCH -N 1                                        # Number of node
#SBATCH -n 96                                       # Number of cores/cpus
#SBATCH -t 02-00:00                                 # Runtime in DD-HH:MM
#SBATCH --mem 600G                                  # Memory for all cores in Gbytes
#SBATCH --mail-type=ALL                             # BEGIN,END,ALL
#SBATCH --mail-user=mymail                          # Email address

# ---------------------------------
# Version v1.7
# ---------------------------------
# author: Nicolas Nesi, Benedicte Langlois
# University Caen Normandy, DYNAMICURE INSERM UMR 1311
# Date: 19/03/2026
# Change : Conda update on autral cluster
# ---------------------------------

# ---------------------------------
# Variables and Paths
# ---------------------------------
# Positional parameters
GROUP="${1}"
PROJECT="${2}"
RUN="${3}"
MINLENGTH="${4}"
MAXLENGTH="${5}"
EMUDATABASE="${6}"

# Paths
FOLDER="/$GROUP/$PROJECT"
PATH1="$FOLDER/CleanedReads_Nanopore/$RUN/NoRepeats"
PATH2="$FOLDER/TaxonomicProfile"
SCRIPTS="/PathToDatabase/Various_Scripts_for_various_purposes"

# Databases
PATHDBEMU=/PathToDatabaseFolder/"${EMUDATABASE}"


# Array job
SAMPLE="$(sed -n -e "${SLURM_ARRAY_TASK_ID}p" $FOLDER/Scripts/List_samples_$RUN.txt)"
RUNDATE="$(date '+%Y-%m-%d')"
THREADS=96
# ---------------------------------

# ---------------------------------
# Copy input data to LOCAL_WORK_DIR
# ---------------------------------
cp "${PATH1}"/"${SAMPLE}"_TrimmedCleanedReads_min"${MINLENGTH}"_max"${MAXLENGTH}".fastq.gz "${LOCAL_WORK_DIR}"
cd "${LOCAL_WORK_DIR}"/

gunzip *.fastq.gz

# Generate setting file of the analysis:
printf "Analysis run the: $RUNDATE \n
Working directory: $PWD \n
Paths variables are: group $GROUP project $PROJECT and analyses of the run $RUN \n
Taxonomic profile perfomed with Emu using the database $EMUDATABASE \n"

echo Working directory: "${PWD}"
# ---------------------------------

# ---------------------------------
# Environments
# ---------------------------------
module purge
module load py_env/miniconda3/25.7.0
eval "$(conda shell.bash hook)"
conda activate emu_env
# include:
# emu=3.5.1
# ---------------------------------

# ---------------------------------
# Classify Reads using Emu
# ---------------------------------
echo -ne "Running EMU with database $EMUDATABASE on sample: $SAMPLE"

emu abundance \
"${SAMPLE}"_TrimmedCleanedReads_min"${MINLENGTH}"_max"${MAXLENGTH}".fastq \
--type map-ont \
--db "${PATHDBEMU}" \
--keep-files \
--keep-counts \
--keep-read-assignments \
--output-unclassified \
--output-dir ./results \
--N 50 \
--min-abundance 0.0001 \
--output-basename "${SAMPLE}" \
--threads "${THREADS}" 2>&1 | tee -a "${SAMPLE}_EMU_db${EMUDATABASE}_run${RUNDATE}.log"
# ---------------------------------

# ---------------------------------
# Environments
# ---------------------------------
module purge
module load py_env/miniconda3/25.7.0
eval "$(conda shell.bash hook)"
conda activate taxoprofile_env
# include:
#
# KronaTools=2.8.1
# ---------------------------------
#
# ---------------------------------
# Generate Krona outputs
# ---------------------------------
# EMU Krona
seqkit stats -T "${SAMPLE}"_TrimmedCleanedReads_min"${MINLENGTH}"_max"${MAXLENGTH}".fastq | csvtk cut -t -f "num_seqs" | csvtk del-header > "${SAMPLE}_readcount.txt"
python "${SCRIPTS}"/create_tsv_for_krona.py ./results/"${SAMPLE}_rel-abundance-threshold-0.0001.tsv" "${SAMPLE}_readcount.txt" "${SAMPLE}_EMU_Krona_input_0.0001.txt"
python "${SCRIPTS}"/create_tsv_for_krona.py ./results/"${SAMPLE}_rel-abundance.tsv" "${SAMPLE}_readcount.txt" "${SAMPLE}_EMU_Krona_input.txt"

ktImportText "${SAMPLE}_EMU_Krona_input_0.0001.txt" -o "${SAMPLE}_db${EMUDATABASE}_EMU_0.0001_Krona.html"
ktImportText "${SAMPLE}_EMU_Krona_input.txt" -o "${SAMPLE}_db${EMUDATABASE}_EMU_Krona.html"
# ---------------------------------

# ---------------------------------
# Create output directories and move outputs
# ---------------------------------
# Outputs Emu
mkdir -p \
    "${PATH2}/EMU_${RUN}_database${TYPEDB}/Krona" \
    "${PATH2}/EMU_${RUN}_database${TYPEDB}/sam" \
    "${PATH2}/EMU_${RUN}_database${TYPEDB}/tsv" \
    "${PATH2}/EMU_${RUN}_database${TYPEDB}/NoHit"

mv "${LOCAL_WORK_DIR}/results/${SAMPLE}_emu_alignments.sam" "${PATH2}/EMU_${RUN}_database${TYPEDB}/sam"
mv "${LOCAL_WORK_DIR}/results/${SAMPLE}_unclassified_mapped.fastq" "${PATH2}/EMU_${RUN}_database${TYPEDB}/NoHit"
mv "${LOCAL_WORK_DIR}/results/${SAMPLE}_mapped.fastq" "${PATH2}/EMU_${RUN}_database${TYPEDB}/NoHit"
mv "${LOCAL_WORK_DIR}"/results/"${SAMPLE}"_rel-abundance* "${PATH2}/EMU_${RUN}_database${TYPEDB}/tsv"
mv "${LOCAL_WORK_DIR}"/results/"${SAMPLE}_read-assignment-distributions.tsv" "${PATH2}/EMU_${RUN}_database${TYPEDB}/tsv"
mv "${LOCAL_WORK_DIR}/${SAMPLE}_readcount.txt" "${PATH2}/EMU_${RUN}_database${TYPEDB}"
mv "${SAMPLE}_EMU_Krona_input.txt" "${PATH2}/EMU_${RUN}_database${TYPEDB}/Krona"
mv "${SAMPLE}_db${EMUDATABASE}_EMU_Krona.html" "${PATH2}/EMU_${RUN}_database${TYPEDB}/Krona"

if [[ ! -d "${FOLDER}/Log/${RUN}_run${RUNDATE}" ]]; then
   mkdir -p "${FOLDER}/Log/${RUN}_run${RUNDATE}"
fi
mv *.log "${FOLDER}/Log/${RUN}_run${RUNDATE}"
# ---------------------------------

# ---------------------------------
# Cleaning Working Directory
# ---------------------------------
rm -R "${LOCAL_WORK_DIR}"/*
# ---------------------------------

# ---------------------------------
mv "${FOLDER}"/Scripts/P03_TaxoProfile."${SLURM_ARRAY_TASK_ID}".* "${FOLDER}/Scripts/Sbatch_log"
#rm -f "${FOLDER}"/Scripts/P03_TaxoProfile.*.*.out
# ---------------------------------
