require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
file = 'example1'

# Part 1
# This almost feels like cheating, the input is valid Ruby...
acc = 2026
input = File.read(file)
eval(input)
puts "Location ID for item 2026: #{acc}"
