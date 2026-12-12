# Day 52 — Transcription & Translation

#Goal:** Use Biopython to simulate the central dogma, DNA to RNA to protein, in code.

## Key concepts:
# - .transcribe() — converts DNA sequence to RNA (T becomes U)
# - .translate() — converts RNA (or DNA directly) into a protein sequence, using the genetic code
# - Stop codons appear as "*" in the translated output

from Bio.Seq import Seq

dna_seq = Seq("ATGGCCATTGTAATGGGCCGCTGAAAGGGTGCCCGATAG")

# DNA to RNA (transcription)
rna_seq = dna_seq.transcribe()
print("RNA:", rna_seq)

# RNA to protein (translation)
protein_seq = rna_seq.translate()
print("Protein:", protein_seq)

# Or go straight from DNA to protein
protein_direct = dna_seq.translate()
print("Protein (direct):", protein_direct)