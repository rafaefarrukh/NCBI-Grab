# NCBIG

Download large number of DNA sequences from NCBI with internet connectivity issues.

# Requirements
- bash
- [NCBI datasets](https://www.ncbi.nlm.nih.gov/datasets/docs/v2/command-line-tools/download-and-install/)
- [SeqKit](https://bioinf.shenwei.me/seqkit/) (optional) to remove duplicates

# Instructions
1. Go to NCBI Web Server and select your desired sequences.
2. Download "Results Table" as csv file. Ensure
    - Only "Accession ID (with version)" is selected.
    - The file is downloaded in the working directory.
3. Run the script.
    - working directory: the directory where you have saved the csv file and where the final fasta file will be stored.
    - filename: name of the csv file downloaded from NCBI. The default filename is "sequences.csv".
    - id/file: number of accession IDs per txt file. The default is 1000.
    - max retries: the number of times the script will attempt to download a file in one instance. The default is 5.
    - threshold: the percentage by which the maximum file size will be scaled to check partial downloads. The default value is 90%. If your sequences have low homology, keep a lower threshold (~80%) and vice versa.

# Motivativon

**Problem:** Suppose you want to download a large number of sequences from NCBI but you have internet issues, e.g. whenever you download sequences, the connection drops and the download fails. This becomes more and more annoying when you have larger and larger files.  
**Solution:** Don't download one large file. Instead download a large number of small files. So when a download does fail, only one file will be affected which can be re-downloaded.

**Problem:** This method requires constant supervision to check which downloads failed and need to be repeated.  
**Solution:** Write a script which automatically detects which files were not downloaded and repeat their downloads.

**Problem:** If the connection drops during a download, the file will be partially downloaded and will pass the previous inspection despite being incomplete.  
**Assumption:** The sequences being downloaded have similar homology and hence the downloaded files will have similar sizes.  
**Solution:** Determine the maximum file size among all downloaded files. Scale it to get a threshold value (e.g. 90% of maximum). All downloaded files which have size less than the threshold must then be incomplete and should be redownloaded.

**Problem:** What if you are downloading 1000 sequences per file but the last file has only 200 sequences. Then according to the previous solution, it will be assumed to be incomplete and the script will attempt to download it again and again.  
**Solution?:** I do not have a proper solution for this right now. Currently, the script gives up after two tries.

# Methodology
1. The csv files contains only the accession IDs.
2. Numerous txt files are made, each containing same number of IDs (except possibly the last file).
3. The command line tool "datasets" is used in a for loop to download the sequences.
4. The number of files is checked to ensure all files are downloaded.
5. The file size is compared to the scaled maximum file size to ensure all files are completly downloaded.
6. Seqkit is used to remove duplicates

# Script Issues to Address
- does not account for data usage, only connectivity strength.
- only for viral sequences.
- some solutions are highly situation specific.
- - kind of jank.
