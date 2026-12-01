require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
#file = 'example1'

ids = Hash.new(0)
File.read(file).rstrip.split("\n").each do |line|
  ids[line.to_i] += 1
end

sorted_ids = ids.sort_by(&:last).map(&:first)

# Part 1
puts "Product of 3 most common IDs: #{sorted_ids.last(3).inject(:*)}"

# Part 2
puts "Product of 3 least common IDs: #{sorted_ids.first(3).inject(:*)}"
