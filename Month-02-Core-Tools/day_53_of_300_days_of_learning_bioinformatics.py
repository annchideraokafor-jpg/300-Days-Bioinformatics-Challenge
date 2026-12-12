### Day 53: Introduction to Biopython

#Biopython is a Python library for bioinformatics used to analyze DNA, RNA, and protein sequences.

#**Objective:** Learn to create and manipulate biological sequences using the `Seq` object.

#**Application:** DNA sequence analysis and computational biology.


from Bio.Seq import Seq

dna = Seq("ATGCGTAC")

# Extract the first three nucleotides
print(dna[:3])

# Extract the last three nucleotides
print(dna[-3:])

# Count occurrences of A
print(dna.count("A"))

# Convert the sequence to lowercase
print(dna.lower())