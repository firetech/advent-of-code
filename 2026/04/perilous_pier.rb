require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
#file = 'example1'
#file = 'example2'

input = File.read(file).rstrip.split("\n")

def minimum_length(line)
  1.upto(line.length) do |s|
    map = {}
    possible = true
    line.chars.each_slice(s) do |slice|
      slice.each_with_index do |c, i|
        if c != "?"
          if map[i].nil?
            map[i] = c
          elsif map[i] != c
            possible = false
            break
          end
        end
      end
    end
    if possible
      return s
    end
  end
  raise "No possible for #{line}"
end

# Part 1
@sum1 = 0
input.each do |line|
  @sum1 += minimum_length(line)
end

puts "Minimum sum of barcode lengths: #{@sum1}"

# Part 2
puts "Minimum length for full barcode: #{minimum_length(input.join)}"
