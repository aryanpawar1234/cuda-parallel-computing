# plots/gnuplot_scripts/plot_problem2.gp

set terminal pngcairo enhanced size 1200,800 font 'Arial,12'
set output '../problem2_speedup.png'

set title "Problem 2: Min/Max/Mean Speedup\n(Varying Threads and Blocks)" font ",16"
set xlabel "Configuration Index" font ",14"
set ylabel "Speedup" font ",14"

set grid
set key outside right top

set style data linespoints
set pointsize 1.5

set datafile separator ","

plot '../results/problem2_results.csv' using 0:5 every ::1 with linespoints title "Speedup" lw 2 pt 7 lc rgb "blue"

# Create bar chart for different thread counts
set output '../problem2_threads_comparison.png'
set title "Problem 2: Speedup by Thread Count (Blocks=64)" font ",16"
set xlabel "Threads per Block" font ",14"
set ylabel "Speedup" font ",14"

set style data histogram
set style histogram cluster gap 1
set style fill solid border -1
set boxwidth 0.9

set xtics ("32" 0, "64" 1, "128" 2, "256" 3)

plot '../results/problem2_results.csv' using 5 every 7::6 with histogram title "Speedup" lc rgb "green"

# Create execution time comparison
set output '../problem2_times.png'
set title "Problem 2: Execution Time Comparison" font ",16"
set ylabel "Execution Time (seconds)" font ",14"
set style data linespoints

plot '../results/problem2_results.csv' using 0:3 every ::1 with linespoints title "Parallel Time" lw 2 pt 7 lc rgb "red"