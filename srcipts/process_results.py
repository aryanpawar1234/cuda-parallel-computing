#!/usr/bin/env python3
# scripts/process_results.py

import pandas as pd
import numpy as np
from pathlib import Path

def process_problem1_results():
    """Process matrix squaring results"""
    print("Processing Problem 1: Matrix Squaring...")
    
    results_dir = Path("results")
    
    # Read sequential times
    seq_df = pd.read_csv(results_dir / "sequential_times.csv", 
                         names=['size', 'time'])
    
    # Group by size and calculate average
    seq_avg = seq_df.groupby('size')['time'].mean().to_dict()
    
    # Read parallel times
    par_df = pd.read_csv(results_dir / "parallel_times.csv",
                         names=['size', 'threads', 'blocks', 'time'])
    
    # Calculate average times for each configuration
    par_avg = par_df.groupby(['size', 'threads', 'blocks'])['time'].agg(['mean', 'std'])
    par_avg = par_avg.reset_index()
    
    # Calculate speedup
    par_avg['seq_time'] = par_avg['size'].map(seq_avg)
    par_avg['speedup'] = par_avg['seq_time'] / par_avg['mean']
    
    # Save processed results
    par_avg.to_csv(results_dir / "problem1_results.csv", index=False)
    
    print(f"  Processed {len(par_avg)} configurations")
    print(f"  Best speedup: {par_avg['speedup'].max():.2f}x")
    
    return par_avg

def process_problem2_results():
    """Process min/max/mean results"""
    print("Processing Problem 2: Min/Max/Mean...")
    
    results_dir = Path("results")
    
    # Read sequential times
    seq_df = pd.read_csv(results_dir / "sequential_times.csv",
                         names=['problem', 'time'])
    seq_time = seq_df[seq_df['problem'] == 'minmaxmean']['time'].mean()
    
    # Read parallel times
    par_df = pd.read_csv(results_dir / "parallel_times.csv",
                         names=['problem', 'threads', 'blocks', 'time'])
    par_df = par_df[par_df['problem'] == 'minmaxmean']
    
    # Calculate average times
    par_avg = par_df.groupby(['threads', 'blocks'])['time'].agg(['mean', 'std'])
    par_avg = par_avg.reset_index()
    
    # Calculate speedup
    par_avg['seq_time'] = seq_time
    par_avg['speedup'] = par_avg['seq_time'] / par_avg['mean']
    
    # Save processed results
    par_avg.to_csv(results_dir / "problem2_results.csv", index=False)
    
    print(f"  Processed {len(par_avg)} configurations")
    print(f"  Best speedup: {par_avg['speedup'].max():.2f}x")
    
    return par_avg

def process_problem3_results():
    """Process dot product results"""
    print("Processing Problem 3: Dot Product...")
    
    results_dir = Path("results")
    
    # Read sequential times
    seq_df = pd.read_csv(results_dir / "sequential_times.csv",
                         names=['problem', 'time'])
    seq_time = seq_df[seq_df['problem'] == 'dotproduct']['time'].mean()
    
    # Read parallel times
    par_df = pd.read_csv(results_dir / "parallel_times.csv",
                         names=['problem', 'threads', 'blocks', 'time'])
    par_df = par_df[par_df['problem'] == 'dotproduct']
    
    # Calculate average times
    par_avg = par_df.groupby(['threads', 'blocks'])['time'].agg(['mean', 'std'])
    par_avg = par_avg.reset_index()
    
    # Calculate speedup
    par_avg['seq_time'] = seq_time
    par_avg['speedup'] = par_avg['seq_time'] / par_avg['mean']
    
    # Save processed results
    par_avg.to_csv(results_dir / "problem3_results.csv", index=False)
    
    print(f"  Processed {len(par_avg)} configurations")
    print(f"  Best speedup: {par_avg['speedup'].max():.2f}x")
    
    return par_avg

def create_excel_report(p1_df, p2_df, p3_df):
    """Create Excel workbook with all results"""
    print("\nCreating Excel report...")
    
    results_dir = Path("results")
    excel_file = results_dir / "TEAM01_ASSIGN01.xlsx"
    
    with pd.ExcelWriter(excel_file, engine='openpyxl') as writer:
        # Problem 1 - separate sheets for each matrix size
        for size in [2048, 4096, 8192]:
            df_size = p1_df[p1_df['size'] == size].copy()
            df_size = df_size[['threads', 'blocks', 'mean', 'std', 'speedup']]
            df_size.columns = ['Threads', 'Blocks', 'Avg Time (s)', 'Std Dev', 'Speedup']
            df_size.to_excel(writer, sheet_name=f'Problem1_{size}x{size}', index=False)
        
        # Problem 2
        p2_out = p2_df[['threads', 'blocks', 'mean', 'std', 'speedup']].copy()
        p2_out.columns = ['Threads', 'Blocks', 'Avg Time (s)', 'Std Dev', 'Speedup']
        p2_out.to_excel(writer, sheet_name='Problem2_MinMaxMean', index=False)
        
        # Problem 3
        p3_out = p3_df[['threads', 'blocks', 'mean', 'std', 'speedup']].copy()
        p3_out.columns = ['Threads', 'Blocks', 'Avg Time (s)', 'Std Dev', 'Speedup']
        p3_out.to_excel(writer, sheet_name='Problem3_DotProduct', index=False)
    
    print(f"  Excel report saved: {excel_file}")

def main():
    print("=" * 50)
    print("Processing Experiment Results")
    print("=" * 50)
    
    # Ensure results directory exists
    Path("results").mkdir(exist_ok=True)
    
    # Process each problem
    p1_df = process_problem1_results()
    p2_df = process_problem2_results()
    p3_df = process_problem3_results()
    
    # Create Excel report
    create_excel_report(p1_df, p2_df, p3_df)
    
    print("\n" + "=" * 50)
    print("Processing completed!")
    print("=" * 50)

if __name__ == "__main__":
    main()