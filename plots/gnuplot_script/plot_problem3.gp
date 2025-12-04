# plots/gnuplot_scripts/plot_problem3.gp

set terminal pngcairo enhanced size 1200,800 font 'Arial,12'
set output '../problem3_speedup.png'

set title "Problem 3: Dot Product Speedup\n(Varying Threads and Blocks)" font ",16"
set xlabel "Configuration Index" font ",14"
set ylabel "Speedup" font ",14"

set grid
set key outside right top

set style data linespoints
set pointsize 1.5

set datafile separator ","

plot '../results/problem3_results.csv' using 0:5 every ::1 with linespoints title "Speedup" lw 2 pt 7 lc rgb "purple"

# Create comparison by blocks
set output '../problem3_blocks_comparison.png'
set title "Problem 3: Speedup by Block Count (Threads=256)" font ",16"
set xlabel "Number of Blocks" font ",14"
set ylabel "Speedup" font ",14"

set xtics ("1" 0, "2" 1, "4" 2, "8" 3, "16" 4, "32" 5, "64" 6)
set style data histogram
set style histogram cluster gap 1
set style fill solid border -1

plot '../results/problem3_results.csv' using 5 every ::24 with histogram title "Speedup" lc rgb "orange"

# Create execution time plot
set output '../problem3_times.png'
set title "Problem 3: Execution Time" font ",16"
set ylabel "Execution Time (seconds)" font ",14"
set style data linespoints

plot '../results/problem3_results.csv' using 0:3 every ::1 with linespoints title "Parallel Time" lw 2 pt 7 lc rgb "blue"