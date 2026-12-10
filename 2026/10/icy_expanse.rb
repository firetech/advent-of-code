require 'set'
require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
#file = 'example1'

@map = File.read(file).rstrip.split("\n\n").map { |r| r.split("\n").map(&:chars) }
@robots = []
@map.each do |region|
  region_robots = []
  region.each_with_index do |line, y|
    line.each_with_index do |char, x|
      region_robots << [x, y] if char == '@'
    end
  end
  @robots << region_robots
end

NEIGHBOURS = [
  [ 1,  0],  # Right
  [ 0,  1],  # Down
  [-1,  0],  # Left
  [ 0, -1],  # Up
]

# Part 1
@steps_individual = []
@robots.each_with_index do |region_robots, r|
  region_steps = 0
  region_robots.each do |start|
    queue = [[*start, 0]]
    visited = Set[start]
    until queue.empty?
      x, y, steps = queue.shift

      if @map[r][y][x] == 'S'
        region_steps += steps
        break
      end

      nsteps = steps + 1
      NEIGHBOURS.each do |dx, dy|
        nx = x + dx
        ny = y + dy
        next if @map[r][ny][nx] == '#'
        npos = [nx, ny]
        next if visited.include?(npos)
        visited << npos
        queue << [*npos, nsteps]
      end
    end
  end
  @steps_individual << region_steps
end

puts "Product of instructions to shelter per region: #{@steps.inject(&:*)}"
