require 'set'
require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
#file = 'example1'
#file = 'example2'
#file = 'example3'

COST = {
  '|' => 2,
  '-' => 3,
  'F' => 5,
  '7' => 7,
  'L' => 11,
  'J' => 13,
}
COST.default = 0

@map = File.read(file).rstrip.split("\n").map(&:chars)
@width = @map.first.length
@height = @map.length
@connections = {}
@map.each_with_index do |line, y|
  line.each_with_index do |char, x|
    pos = [x, y]
    case char
    when '#'
      # do nothing
    when '.'
      @connections[pos] = Set[[x, y-1], [x-1, y], [x+1, y], [x, y+1]]
    when '|'
      @connections[pos] = Set[[x, y-1], [x, y+1]]
    when '-'
      @connections[pos] = Set[[x-1, y], [x+1, y]]
    when 'F'
      @connections[pos] = Set[[x, y+1], [x+1, y]]
    when '7'
      @connections[pos] = Set[[x, y+1], [x-1, y]]
    when 'L'
      @connections[pos] = Set[[x, y-1], [x+1, y]]
    when 'J'
      @connections[pos] = Set[[x, y-1], [x-1, y]]
    else
      raise "Unknown map char: '#{char}'"
    end
  end
end

def to_char(x, y, connections)
  if connections.nil?
    return '#'
  elsif connections == Set[[x, y-1], [x, y+1]]
    return '|'
  elsif connections == Set[[x-1, y], [x+1, y]]
    return '-'
  elsif connections == Set[[x, y+1], [x+1, y]]
    return 'F'
  elsif connections == Set[[x, y+1], [x-1, y]]
    return '7'
  elsif connections == Set[[x, y-1], [x+1, y]]
    return 'L'
  elsif connections == Set[[x, y-1], [x-1, y]]
    return 'J'
  else
    return '.'
  end
end

# Part 1
def deduce(full = false)
  begin
    changed = false
    @connections.each_key do |pos|
      conns = @connections[pos]
      conns.filter! do |npos|
        if @connections.has_key?(npos) and @connections[npos].include?(pos)
          true
        else
          changed = true
          false
        end
      end
      locked_conns = conns.filter { |c| @connections[c].count == 2 }.to_set
      if locked_conns.count == 2
        conns.filter! do |npos|
          if locked_conns.include?(npos)
            true
          else
            changed = true
            false
          end
        end
      end

      if full and locked_conns.count == 1
        # Try to walk the loop
        current_pos = pos
        next_pos = locked_conns.first
        count = 2
        while @connections[next_pos].count == 2
          prev_pos = current_pos
          current_pos = next_pos
          next_pos = @connections[current_pos].find { |p| p != prev_pos }
          count += 1
        end
        if count < @connections.count and conns.include?(next_pos)
          conns.delete(next_pos)
          changed = true
        end
      end
    end
  end while changed
end

def print_time
  print_time = 0
  0.upto(@height-1).each do |y|
    0.upto(@width-1).each do |x|
      print_time += COST[to_char(x, y, @connections[[x,y]])] * (1 + y + x*1000)
    end
  end
  return print_time
end

# Part 1
deduce
puts "Print time of board with deducible traces: #{print_time}"

# Part 2
deduce(true)
puts "Print time of full board: #{print_time}"
