require 'set'
require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file(); p2_goal = [[47,30], [29,59], [56,35], 2026]
#file = 'example1'; p2_goal = [[11,20], [10,22], [12,20], 7]

@connections = {}
File.read(file).rstrip.split("\n").each do |line|
  case line
  when /\A(\d+)-((?:\d+(?:,|\z))+)/
    l = Regexp.last_match(1).to_i
    @connections[l] ||= []
    Regexp.last_match(2).split(',').each do |right|
      r = right.to_i
      @connections[l] << r
      @connections[r] ||= []
      @connections[r] << l
    end
  else
    raise "Malformed line: '#{line}'"
  end
end

def bfs(start)
  queue = [[start, 0]]
  dist = Hash.new(Float::INFINITY)
  dist[start] = 0
  until queue.empty?
    node, d = queue.shift
    nd = d + 1
    @connections[node].each do |neighbour|
      next if nd >= dist[neighbour]
      dist[neighbour] = nd
      queue << [neighbour, nd]
    end
  end
  return dist
end

@grid_size = Math.sqrt(@connections.length).to_i
raise "Ehm?" if @grid_size*@grid_size != @connections.length
@corners = @connections.filter { |_id, neighbours| neighbours.length == 2 }.keys
first_corner = @corners.first
dist1 = bfs(first_corner)
dist2 = nil
@corners.each do |c|
  if dist1[c] == @grid_size - 1
    dist2 = bfs(c)
    break
  end
end
@map = Array.new(@grid_size) { Array.new(@grid_size) }
max = @grid_size - 1
@connections.each_key do |node|
  d1 = dist1[node]
  d2 = dist2[node]
  x = (d1 - d2 + max)/2
  y = (d1 + d2 - max)/2
  @map[y][x] = node
end

# Part 1
puts "Middle node: #{@map[@grid_size/2][@grid_size/2]}"

# Part 2
(x1g, y1g), (x2g, y2g), (x3g, y3g), target = p2_goal
found = false
# Flipping and rotation logic gracefully stolen from 2020/20/puzzle_simpler.rb :)
t_map = @map.transpose
[
  @map, # original
  @map.reverse, # flipped vertically
  @map.map(&:reverse), # flipped horizontally
  @map.map(&:reverse).reverse, # both flipped (rotated 180deg)
  t_map, # ...and the same for the transposed data (flipped diagonally)
  t_map.reverse,
  t_map.map(&:reverse),
  t_map.map(&:reverse).reverse
].each do |map|
  coords = {}
  map.each_with_index do |row, y|
    row.each_with_index do |node, x|
      coords[node] = [x, y]
    end
  end
  x1, y1 = coords[1]
  dx = x1g-x1
  dy = y1g-y1
  x2, y2 = coords[2]
  x3, y3 = coords[3]
  if x2+dx == x2g and y2+dy == y2g and
      x3+dx == x3g and y3+dy == y3g
    tx, ty = coords[target]
    puts "Correct coordinates of #{target}: #{tx+dx},#{ty+dy}"
    found = true
    break
  end
end
raise "Ehm?" unless found
