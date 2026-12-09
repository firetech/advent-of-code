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
@unknown = Set[]
@map.each_with_index do |line, y|
  line.each_with_index do |char, x|
    pos = [x, y]
    case char
    when '#'
      @connections[pos] = Set[]
    when '.'
      @unknown << pos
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

def neighbours(x, y)
  neighbours = [
    [x, y-1],
    [x-1, y],
    [x+1, y],
    [x, y+1],
  ]
  neighbours.filter! do |x, y|
    x.between?(0, @width-1) and y.between?(0, @height-1)
  end
  return neighbours
end

def to_char(x, y, connections)
  if connections == Set[[x, y-1], [x, y+1]]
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
    raise "Unknown connection at [#{x}, #{y}]: #{connections}"
  end
end

# Part 1
begin
  changed = false
  @unknown.to_a.each do |pos|  # to_a is cheap clone for modification
    x, y = pos
    possible_neighbours = Set[]
    connected_neighbours = Set[]
    neighbours(x, y).each do |npos|
      nconn = @connections[npos]
      possible_neighbours << npos if (nconn.nil? or nconn.include?(pos))
      connected_neighbours << npos if (not nconn.nil? and nconn.include?(pos))
    end
    if connected_neighbours.length == 2
      possible_neighbours = connected_neighbours
    end
    if possible_neighbours.length == 2
      @connections[pos] = possible_neighbours
      @map[y][x] = to_char(x, y, possible_neighbours)
      @unknown.delete(pos)
      changed = true
    end
  end
end while changed
print_time = 0
@map.each_with_index do |line, y|
  line.each_with_index do |char, x|
    print_time += COST[char] * (1 + y + x*1000)
  end
end
puts "Print time of board with deducible traces: #{print_time}"
