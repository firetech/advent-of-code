require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
#file= 'example1'
#file= 'example2'

CYCLE = [ 'r', 'o', 'y', 'g', 'b', 'v']

@instructions = File.read(file).rstrip.chars

# Part 1
@steps1 = 0
current = CYCLE.first
@instructions.each do |instruction|
  to_next = (CYCLE.index(instruction) - CYCLE.index(current)) % (CYCLE.length)
  if to_next == 0
    to_next = CYCLE.length
  end
  @steps1 += to_next
  current = instruction
end
puts "Steps to follow instructions: #{@steps1}"

# Part 2
@instr_count = Hash.new(0)
@instructions.each do |instruction|
  @instr_count[instruction] += 1
end
current = CYCLE.first
@steps2 = 0
until @instr_count.empty?
  max_dist = 0
  next_color = nil
  @instr_count.each do |color, count|
    dist = (CYCLE.index(color) - CYCLE.index(current)) % (CYCLE.length)
    if dist == 0
      dist = CYCLE.length
    end
    if dist > max_dist
      max_dist = dist
      next_color = color
    end
  end
  @steps2 += max_dist
  current = next_color
  @instr_count[next_color] -= 1
  if @instr_count[next_color] == 0
    @instr_count.delete(next_color)
  end
end
puts "Steps to follow instructions in optimal order: #{@steps2}"
