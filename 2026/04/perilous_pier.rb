require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
#file = 'example1'
#file = 'example2'

input = File.read(file).rstrip.split("\n")

def minimum_length(line)
  sparse_line = {}
  line.each_char.with_index do |c, i|
    sparse_line[i] = c if c != "?"
  end
  1.upto(line.length) do |s|
    map = Array.new(s)
    possible = true
    sparse_line.each do |i, c|
      p = i % s
      if map[p].nil?
        map[p] = c
      elsif map[p] != c
        possible = false
        break
      end
    end
    return s if possible
  end
end

# Part 1
min_sum = input.sum do |line|
  minimum_length(line)
end
puts "Minimum sum of barcode lengths: #{min_sum}"

# Part 2
puts "Minimum length for full barcode: #{minimum_length(input.join)}"
