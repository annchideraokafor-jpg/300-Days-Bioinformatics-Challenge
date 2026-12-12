### Day 54: DNA Sequence Operations

#Aim:** Learn basic DNA sequence manipulation using Biopython.

#- `complement()`: Returns the complementary DNA sequence.
#- `reverse_complement()`: Returns the complementary sequence in reverse order.
#- `transcribe()`: Converts a DNA sequence into RNA.



from Bio.Seq import Seq

dna = Seq("ATGCGTAC")
print(dna)
print("Complement:", dna.complement())
print("Reverse complement:", dna.reverse_complement())
print("RNA:", dna.transcribe())