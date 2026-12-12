### Day 56: DNA Sequence Analysis

#*Aim:** Analyse DNA sequences using Biopython.

#*Key concepts:**
#- Sequence length
#- Nucleotide counting
#- GC content calculation

#**GC content** is the percentage of nucleotides in a DNA sequence that are guanine (G) or cytosine (C).

#**Application:** Sequence statistics help describe DNA composition and support quality assessment and comparative genomic analysis.


from Bio.Seq import Seq

dna = Seq("ATGCGCGATATGC")

print("DNA sequence:", dna)
print("Sequence length:", len(dna))

for base in "ATGC":
    print(f"{base}: {dna.count(base)}")

    gc_count = dna.count("G") + dna.count("C")
gc_content = (gc_count / len(dna)) * 100

print(f"GC content: {gc_content:.2f}%")

sequence = Seq("ATATGCGCGC")

length = len(sequence)
gc = sequence.count("G") + sequence.count("C")
gc_percentage = (gc / length) * 100

print("Sequence:", sequence)
print("Length:", length)
print("GC content:", round(gc_percentage, 2), "%")

