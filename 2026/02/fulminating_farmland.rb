require_relative '../../lib/aoc'

input = ARGV[0] || AOC.input_file()
#file= 'example1'
#file= 'example2'

CYCLE = 'roygbv'.each_char.with_index.to_h

if File.file?(input)
  input = File.read(input).rstrip
end
@instructions = input.chars

def distance(from, to)
  if to == from
    return CYCLE.length
  end
  return (CYCLE[to] - CYCLE[from]) % (CYCLE.length)
end

# Part 1
@steps1 = 0
current = CYCLE.keys.first
@instructions.each do |instruction|
  @steps1 += distance(current, instruction)
  current = instruction
end
puts "Steps to follow instructions: #{@steps1}"

# Part 2
@instr_count = Hash.new(0)
@instructions.each do |instruction|
  @instr_count[instruction] += 1
end
current = CYCLE.keys.first
@steps2 = 0
until @instr_count.empty?
  max_dist = 0
  next_color = nil
  next_count = nil
  @instr_count.each do |color, count|
    dist = distance(current, color)
    if dist > max_dist
      max_dist = dist
      next_color = color
      next_count = count
    end
  end
  @steps2 += max_dist + (next_count - 1) * CYCLE.length
  @instr_count.delete(next_color)
  current = next_color
end
puts "Steps to follow instructions in optimal order: #{@steps2}"
