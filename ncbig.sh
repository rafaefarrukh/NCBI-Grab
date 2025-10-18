##################################################

# USER INPUTS

echo "=================================================================================================="
echo "=================================================================================================="
## work dir
read -p "Working Directory: " wd
echo
# filename
read -p "File Name (press enter to use default name): " filename
filename=${id:-sequences.csv}
echo "$id Accesion IDs per file"
echo

# id/file
read -p "Number of IDs per Text File (press enter to use default value): " id
id=${id:-1000}
echo "$id Accesion IDs per file"
echo
# max retries
read -p "Max number of Retires (press enter to use default value): " max_retries
max_retries=${max_retries:-5}
echo "Maximum $max_retries retries will be made"
echo
# threshold
read -p "Threshold (in percentage) (press enter to use default value): " th
th=${th:-90}
echo "Threshold is "$th"%"
echo

echo "=================================================================================================="
echo "=================================================================================================="

echo

##################################################

# FUNCTION

download_file() {
    local txt_file="$1"
    local base_name
    base_name=$(basename "$txt_file" .txt)
    local zip_file="zip/${base_name}.zip"
    local retries=0
    
    printf "START ---- Downloading: %s\n" "$base_name"
    
    while [ $retries -lt $max_retries ]; do
    datasets download virus genome accession --inputfile "$txt_file" --filename "$zip_file"
    if [ $? -eq 0 ]; then
    printf "SUCCESS ---- Downloaded: %s\n\n" "$base_name"
    return 0 # Success
    else
        retries=$((retries + 1))
    echo "FAIL: Download failed for $base_name. Retrying ($retries/$max_retries)..."
    sleep 5 # Wait 5 seconds before retrying
    fi
    done
    
    printf "ERROR ---- Could not download %s after %s attempts.\n\n" "$base_name" "$max_retries"
    return 1 # Failure
}

##################################################

# SETUP

## change into work dir
cd $wd
## set up dir
mkdir -p "$wd"/{txt,zip,fasta}

## split files
split -l "$id" -d $filename txt/file_
for i in $(find txt/file_*); do
mv -- "$i" "$i.txt"
done

echo

##################################################

# INITIAL RUN

echo "=================================================================================================="
echo "INITIAL RUN START"
echo "=================================================================================================="

for i in txt/*.txt; do
download_file "$i"
done

echo "=================================================================================================="
echo "INITIAL RUN END"
echo "=================================================================================================="
echo

##################################################

# CHECK NUMBER OF FILES

echo "=================================================================================================="
echo "CHECK IF ALL TXT FILES HAVE BEEN DOWNLOADED"
echo "=================================================================================================="

for i in txt/*.txt; do
if [ -f zip/$(basename "$i" .txt).zip ]; then
echo "$(basename "$i" .txt) has been downloaded"
else
echo "Retrying $(basename "$i" .txt)"
download_file "$i"
fi
done

echo "=================================================================================================="
echo "NUMBER OF FILES VERFIFIED"
echo "=================================================================================================="

echo

##################################################

# CHECK FILE SIZE

echo "=================================================================================================="
echo "CHECKING FILES SIZE"
echo "=================================================================================================="

declare -i max=$(stat -c "%s" zip/* | sort -nr | head -n 1)
thres=$((max * $th / 100))
threshold=${thres/.*}
find zip -type f -size -"$threshold"c
incomplete=$(find . -type f -size -"$threshold"c)
if [ "$?" == "0" ]; then
echo "All files were correctly downloaded"
else
    echo "Some files were not downloaded correctly"
    for i in $incomplete
    do
    download_file txt/$(basename "$i" .zip).txt
    done

fi

echo "=================================================================================================="
echo "FILE SIZE VERIFIED"
echo "=================================================================================================="

echo

##################################################

# UNZIPPING AND MERGE

echo "=================================================================================================="
echo "EXTRACTING AND MERGING FILES"
echo "=================================================================================================="


## empty file to merge all FASTA files
> sequence.dup.fasta

for i in txt/*.txt
do
# extract
unzip zip/$(basename "$i" .txt).zip -d fasta/$(basename "$i" .txt)
# add all seqs to empty file
cat fasta/$(basename "$i" .txt)/ncbi_dataset/data/genomic.fna >> sequence.dup.fasta
done

# remove duplicates
echo "Removing Duplicates"
seqkit rmdup -s < sequence.dup.fasta > sequence.fasta

echo

##################################################

# FINAL

echo "=================================================================================================="
echo "FINAL FASTA FILE PREPARED"
echo "=================================================================================================="

# show summary of file
seqkit stats sequence.fasta

## remove unwanted files and dir
rm -rf {txt,zip,fasta}
rm ./sequence.dup.fasta

##################################################
