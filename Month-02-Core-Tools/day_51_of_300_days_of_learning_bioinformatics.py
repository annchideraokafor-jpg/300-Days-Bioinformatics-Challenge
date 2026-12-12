# Day 51 — Biopython Setup & Reading Sequences

#Goal:** Install Biopython and create a first Seq object, practicing basic DNA sequence operations.

## Key concepts:
#  Seq() — Biopython's way of representing a biological sequence
# .complement() — gives the complementary DNA strand
# .reverse_complement() — gives the reverse complement (what the opposite strand reads 5' to 3')

# First time using Biopython — install if needed: pip install biopython(terminal)

from Bio.Seq import Seq

# Creating a simple DNA sequence object
dna_seq = Seq("ATGGCCATTGTAATGGGCCGCTGAAAGGGTGCCCGATAG")
print(dna_seq)
print("Length:", len(dna_seq))

# Basic sequence operations
print("Complement:", dna_seq.complement())
print("Reverse complement:", dna_seq.reverse_complement())