import random
import os

def simulate_reads(fasta_path, output_path, num_reads=5000, read_len=100):
    """
    Simulates raw FASTQ reads from a reference FASTA.
    Bakes in a few mutations to test the variant calling pipeline.
    """
    print(f"Reading reference: {fasta_path}")
    if not os.path.exists(fasta_path):
        print(f"Error: {fasta_path} not found!")
        return

    # Load reference sequence (ignore headers)
    with open(fasta_path, 'r') as f:
        ref = "".join([line.strip() for line in f if not line.startswith(">")])
    
    # BAKE IN MUTATIONS! 
    # Let's create a "patient" with 2 specific mutations:
    # 1. Position 1000: C -> G
    # 2. Position 25000: T -> A
    ref_list = list(ref)
    
    original_base_1 = ref_list[1000]
    ref_list[1000] = 'T'
    
    original_base_2 = ref_list[25000]
    ref_list[25000] = 'A'
    
    mutated_ref = "".join(ref_list)
    
    print(f"Baking in mutations: Pos 1001 ({original_base_1}->G) and Pos 25001 ({original_base_2}->A)")
    
    # Generate random reads
    print(f"Simulating {num_reads} reads of length {read_len}...")
    with open(output_path, 'w') as f:
        for i in range(num_reads):
            # Pick a random starting position
            start = random.randint(0, len(mutated_ref) - read_len - 1)
            seq = mutated_ref[start:start+read_len]
            
            # FASTQ files need Quality scores. 
            # 'I' is a high quality score in Phred+33 format.
            qual = "I" * read_len 
            
            # Write in FASTQ format
            f.write(f"@read_{i}\n")
            f.write(f"{seq}\n")
            f.write(f"+\n")
            f.write(f"{qual}\n")

    print(f"Success! Saved to {output_path}")

if __name__ == "__main__":
    # We will assume the script is run from the project root
    simulate_reads("data/reference.fasta", "data/reads.fastq")
