# plots/gnuplot_scripts/plot_problem1.gp

set terminal pngcairo enhanced size 1200,800 font 'Arial,12'
set output '../problem1_speedup.png'

set title "Problem 1: Matrix Squaring Speedup\n(Varying Threads and Blocks)" font ",16"
set xlabel "Configuration (Threads x Blocks)" font ",14"
set ylabel "Speedup" font ",14"

set grid
set key outside right top

set style data linespoints
set pointsize 1.5

# Read data and plot for each matrix size
set datafile separator ","

plot '../results/problem1_results.csv' using 0:7 every ::1 with linespoints title "2048x2048" lw 2 pt 7, \
     '' using 0:7 every ::29 with linespoints title "4096x4096" lw 2 pt 9, \
     '' using 0:7 every ::57 with linespoints title "8192x8192" lw 2 pt 11

# Create separate plot for execution times
set output '../problem1_times.png'
set title "Problem 1: Matrix Squaring Execution Times" font ",16"
set ylabel "Execution Time (seconds)" font ",14"
set logscale y

plot '../results/problem1_results.csv' using 0:4 every ::1 with linespoints title "2048x2048" lw 2 pt 7, \
     '' using 0:4 every ::29 with linespoints title "4096x4096" lw 2 pt 9, \
     '' using 0:4 every ::57 with linespoints title "8192x8192" lw 2 pt 11

# Create heatmap for 8192x8192
set output '../problem1_heatmap_8192.png'
set title "Problem 1: Speedup Heatmap (8192x8192)" font ",16"
set xlabel "Threads per Block" font ",14"
set ylabel "Number of Blocks" font ",14"

unset logscale y
set view map
set palette rgbformulae 33,13,10

splot '../results/problem1_results.csv' using 2:3:7 every ::57 with image notitle