### Day 55: DNA Translation

#Aim:** Learn how to translate DNA and RNA sequences into amino acid sequences using Biopython.

#Key concepts:**
# `transcribe()`: Converts a DNA coding-strand sequence into RNA.
#- `translate()`: Converts nucleotide triplets (codons) into amino acids.
#- `*`: Represents a stop codon.

from Bio.Seq import Seq

dna = Seq("ATGGCCATT")
rna = dna.transcribe()

print("DNA:", dna)
print("RNA:", rna)

protein = rna.translate()

print("Protein:", protein)

print("Translated protein:", dna.translate())

dna = Seq("ATGGCTTAA")

print("DNA:", dna)
print("Protein:", dna.translate())