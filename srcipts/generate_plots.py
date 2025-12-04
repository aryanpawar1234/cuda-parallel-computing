#!/usr/bin/env python3
# scripts/generate_plots.py

import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
import numpy as np
from pathlib import Path

# Set style
plt.style.use('seaborn-v0_8-darkgrid')
sns.set_palette("husl")

def plot_problem1():
    """Generate plots for Problem 1: Matrix Squaring"""
    print("Generating Problem 1 plots...")
    
    df = pd.read_csv('results/problem1_results.csv')
    
    # Plot 1: Speedup comparison for all matrix sizes
    fig, ax = plt.subplots(figsize=(14, 8))
    
    for size in [2048, 4096, 8192]:
        data = df[df['size'] == size].reset_index(drop=True)
        ax.plot(data.index, data['speedup'], marker='o', linewidth=2, 
                markersize=6, label=f'{size}×{size}')
    
    ax.set_xlabel('Configuration Index', fontsize=14, fontweight='bold')
    ax.set_ylabel('Speedup', fontsize=14, fontweight='bold')
    ax.set_title('Problem 1: Matrix Squaring Speedup\n(Varying Threads and Blocks)', 
                 fontsize=16, fontweight='bold')
    ax.legend(fontsize=12, loc='best')
    ax.grid(True, alpha=0.3)
    
    plt.tight_layout()
    plt.savefig('plots/problem1_speedup.png', dpi=300, bbox_inches='tight')
    print("  Saved: plots/problem1_speedup.png")
    
    # Plot 2: Heatmap for 8192×8192
    fig, ax = plt.subplots(figsize=(10, 8))
    
    data_8192 = df[df['size'] == 8192]
    pivot_table = data_8192.pivot(index='blocks', columns='threads', values='speedup')
    
    sns.heatmap(pivot_table, annot=True, fmt='.1f', cmap='RdYlGn', 
                ax=ax, cbar_kws={'label': 'Speedup'})
    ax.set_title('Problem 1: Speedup Heatmap (8192×8192)', 
                 fontsize=16, fontweight='bold')
    ax.set_xlabel('Threads per Block', fontsize=12, fontweight='bold')
    ax.set_ylabel('Number of Blocks', fontsize=12, fontweight='bold')
    
    plt.tight_layout()
    plt.savefig('plots/problem1_heatmap.png', dpi=300, bbox_inches='tight')
    print("  Saved: plots/problem1_heatmap.png")
    
    # Plot 3: Execution time comparison
    fig, ax = plt.subplots(figsize=(14, 8))
    
    for size in [2048, 4096, 8192]:
        data = df[df['size'] == size].reset_index(drop=True)
        ax.plot(data.index, data['mean'], marker='s', linewidth=2, 
                markersize=6, label=f'{size}×{size}')
    
    ax.set_xlabel('Configuration Index', fontsize=14, fontweight='bold')
    ax.set_ylabel('Execution Time (seconds)', fontsize=14, fontweight='bold')
    ax.set_title('Problem 1: Execution Time Comparison', 
                 fontsize=16, fontweight='bold')
    ax.legend(fontsize=12, loc='best')
    ax.grid(True, alpha=0.3)
    ax.set_yscale('log')
    
    plt.tight_layout()
    plt.savefig('plots/problem1_times.png', dpi=300, bbox_inches='tight')
    print("  Saved: plots/problem1_times.png")
    
    plt.close('all')

def plot_problem2():
    """Generate plots for Problem 2: Min/Max/Mean"""
    print("Generating Problem 2 plots...")
    
    df = pd.read_csv('results/problem2_results.csv')
    
    # Plot 1: Overall speedup
    fig, ax = plt.subplots(figsize=(14, 8))
    
    ax.plot(df.index, df['speedup'], marker='o', linewidth=2, 
            markersize=6, color='#2E86AB')
    
    ax.set_xlabel('Configuration Index', fontsize=14, fontweight='bold')
    ax.set_ylabel('Speedup', fontsize=14, fontweight='bold')
    ax.set_title('Problem 2: Min/Max/Mean Speedup\n(Varying Threads and Blocks)', 
                 fontsize=16, fontweight='bold')
    ax.grid(True, alpha=0.3)
    
    # Annotate best configuration
    best_idx = df['speedup'].idxmax()
    best_speedup = df.loc[best_idx, 'speedup']
    best_threads = df.loc[best_idx, 'threads']
    best_blocks = df.loc[best_idx, 'blocks']
    
    ax.annotate(f'Best: {best_speedup:.2f}×\n({int(best_threads)}t, {int(best_blocks)}b)',
                xy=(best_idx, best_speedup),
                xytext=(best_idx + 3, best_speedup - 5),
                arrowprops=dict(arrowstyle='->', color='red', lw=2),
                fontsize=11, fontweight='bold',
                bbox=dict(boxstyle='round,pad=0.5', facecolor='yellow', alpha=0.7))
    
    plt.tight_layout()
    plt.savefig('plots/problem2_speedup.png', dpi=300, bbox_inches='tight')
    print("  Saved: plots/problem2_speedup.png")
    
    # Plot 2: Bar chart by thread count
    fig, ax = plt.subplots(figsize=(12, 8))
    
    # Get data for blocks=64
    data_blocks64 = df[df['blocks'] == 64]
    
    x = np.arange(len(data_blocks64))
    ax.bar(x, data_blocks64['speedup'], color='#06A77D', alpha=0.8, edgecolor='black')
    
    ax.set_xlabel('Threads per Block', fontsize=14, fontweight='bold')
    ax.set_ylabel('Speedup', fontsize=14, fontweight='bold')
    ax.set_title('Problem 2: Speedup by Thread Count (Blocks=64)', 
                 fontsize=16, fontweight='bold')
    ax.set_xticks(x)
    ax.set_xticklabels(data_blocks64['threads'].astype(int))
    ax.grid(True, alpha=0.3, axis='y')
    
    # Add value labels on bars
    for i, v in enumerate(data_blocks64['speedup']):
        ax.text(i, v + 0.5, f'{v:.2f}×', ha='center', fontweight='bold')
    
    plt.tight_layout()
    plt.savefig('plots/problem2_threads.png', dpi=300, bbox_inches='tight')
    print("  Saved: plots/problem2_threads.png")
    
    plt.close('all')

def plot_problem3():
    """Generate plots for Problem 3: Dot Product"""
    print("Generating Problem 3 plots...")
    
    df = pd.read_csv('results/problem3_results.csv')
    
    # Plot 1: Overall speedup
    fig, ax = plt.subplots(figsize=(14, 8))
    
    ax.plot(df.index, df['speedup'], marker='o', linewidth=2, 
            markersize=6, color='#A23B72')
    
    ax.set_xlabel('Configuration Index', fontsize=14, fontweight='bold')
    ax.set_ylabel('Speedup', fontsize=14, fontweight='bold')
    ax.set_title('Problem 3: Dot Product Speedup\n(Varying Threads and Blocks)', 
                 fontsize=16, fontweight='bold')
    ax.grid(True, alpha=0.3)
    
    # Annotate best configuration
    best_idx = df['speedup'].idxmax()
    best_speedup = df.loc[best_idx, 'speedup']
    best_threads = df.loc[best_idx, 'threads']
    best_blocks = df.loc[best_idx, 'blocks']
    
    ax.annotate(f'Best: {best_speedup:.2f}×\n({int(best_threads)}t, {int(best_blocks)}b)',
                xy=(best_idx, best_speedup),
                xytext=(best_idx + 3, best_speedup - 5),
                arrowprops=dict(arrowstyle='->', color='red', lw=2),
                fontsize=11, fontweight='bold',
                bbox=dict(boxstyle='round,pad=0.5', facecolor='yellow', alpha=0.7))
    
    plt.tight_layout()
    plt.savefig('plots/problem3_speedup.png', dpi=300, bbox_inches='tight')
    print("  Saved: plots/problem3_speedup.png")
    
    # Plot 2: Speedup by block count for threads=256
    fig, ax = plt.subplots(figsize=(12, 8))
    
    data_t256 = df[df['threads'] == 256]
    
    x = np.arange(len(data_t256))
    ax.bar(x, data_t256['speedup'], color='#F18F01', alpha=0.8, edgecolor='black')
    
    ax.set_xlabel('Number of Blocks', fontsize=14, fontweight='bold')
    ax.set_ylabel('Speedup', fontsize=14, fontweight='bold')
    ax.set_title('Problem 3: Speedup by Block Count (Threads=256)', 
                 fontsize=16, fontweight='bold')
    ax.set_xticks(x)
    ax.set_xticklabels(data_t256['blocks'].astype(int))
    ax.grid(True, alpha=0.3, axis='y')
    
    # Add value labels on bars
    for i, v in enumerate(data_t256['speedup']):
        ax.text(i, v + 0.5, f'{v:.2f}×', ha='center', fontweight='bold')
    
    plt.tight_layout()
    plt.savefig('plots/problem3_blocks.png', dpi=300, bbox_inches='tight')
    print("  Saved: plots/problem3_blocks.png")
    
    plt.close('all')

def plot_comparison():
    """Generate comparison plot across all problems"""
    print("Generating comparison plot...")
    
    df1 = pd.read_csv('results/problem1_results.csv')
    df2 = pd.read_csv('results/problem2_results.csv')
    df3 = pd.read_csv('results/problem3_results.csv')
    
    fig, ax = plt.subplots(figsize=(12, 8))
    
    # Get max speedup for each problem
    problems = ['Matrix\nSquaring\n(8192²)', 'Min/Max/Mean\n(2³⁰ elements)', 
                'Dot Product\n(10⁹ elements)']
    max_speedups = [
        df1[df1['size'] == 8192]['speedup'].max(),
        df2['speedup'].max(),
        df3['speedup'].max()
    ]
    
    colors = ['#E63946', '#06A77D', '#A23B72']
    bars = ax.bar(problems, max_speedups, color=colors, alpha=0.8, edgecolor='black', linewidth=2)
    
    ax.set_ylabel('Maximum Speedup', fontsize=14, fontweight='bold')
    ax.set_title('Performance Comparison: Maximum Speedup Achieved', 
                 fontsize=16, fontweight='bold')
    ax.grid(True, alpha=0.3, axis='y')
    
    # Add value labels on bars
    for i, (bar, val) in enumerate(zip(bars, max_speedups)):
        height = bar.get_height()
        ax.text(bar.get_x() + bar.get_width()/2., height + 1,
                f'{val:.2f}×', ha='center', va='bottom', fontweight='bold', fontsize=13)
    
    plt.tight_layout()
    plt.savefig('plots/comparison.png', dpi=300, bbox_inches='tight')
    print("  Saved: plots/comparison.png")
    
    plt.close('all')

def main():
    print("=" * 60)
    print("Generating Visualization Plots")
    print("=" * 60)
    
    # Ensure plots directory exists
    Path("plots").mkdir(exist_ok=True)
    
    # Generate plots for each problem
    plot_problem1()
    plot_problem2()
    plot_problem3()
    plot_comparison()
    
    print("\n" + "=" * 60)
    print("All plots generated successfully!")
    print("=" * 60)
    print("\nGenerated files:")
    print("  - plots/problem1_speedup.png")
    print("  - plots/problem1_heatmap.png")
    print("  - plots/problem1_times.png")
    print("  - plots/problem2_speedup.png")
    print("  - plots/problem2_threads.png")
    print("  - plots/problem3_speedup.png")
    print("  - plots/problem3_blocks.png")
    print("  - plots/comparison.png")

if __name__ == "__main__":
    main()