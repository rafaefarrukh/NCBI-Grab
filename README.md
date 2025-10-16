# NCBI Grab

Download large number of viral DNA sequences from NCBI using datasets and batch approach


# Instructions
1. Go to NCBI Web Server.
2. Select desired sequences.
3. Download Results Table as csv file. Ensure only Accesion ID (with version) is selected.
4. Run the script file. Ensure the working directory is the directory containing the csv file.

# Problem and Solution
1. Downloading from NCBI web server directly is risky because the download can fail due to internet issues. Hence instead of downloading one large file, many small files are downloaded. If a download fails, only few files are affected.
2. Download may be incomplete due to internet issues. However the file size should be roughly same provided sequences of similar homology are being downloaded and each txt file has same number of sequences. Hence, the file size is checked to ensure download is complete.

# Methodology
1. The csv files contains only the accession IDs.
2. Numerous txt files are made, each containing same number of IDs.
3. The command line tool datasets used in a for loop to download the sequences.
4. The file numbers are checked to ensure all files are downloaded.
5. The file size is compared to maximum file size to ensure complete download.
6. Seqkit is used to remove duplicates
