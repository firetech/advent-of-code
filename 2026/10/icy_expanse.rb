require 'set'
require_relative '../../lib/aoc'
require_relative '../../lib/priority_queue'

file = ARGV[0] || AOC.input_file()
#file = 'example1'

@map = File.read(file).rstrip.split("\n\n").map { |r| r.split("\n").map(&:chars) }
@robots = []
@shelters = []
@map.each do |region|
  region_robots = []
  region_shelters = []
  region.each_with_index do |line, y|
    line.each_with_index do |char, x|
      region_robots << [x, y] if char == '@'
      region_shelters << [x, y] if char == 'S'
    end
  end
  @robots << region_robots
  @shelters << region_shelters
end

NEIGHBOURS = [
  [ 1,  0],  # Right
  [ 0,  1],  # Down
  [-1,  0],  # Left
  [ 0, -1],  # Up
]

# Part 1
@steps_individual = []
@dist_to_shelter = []
# Do part 1 in reverse (shelters to robots) to prepare for part 2
@shelters.each_with_index do |region_shelters, r|
  region_steps = 0
  region_dist = Hash.new(Float::INFINITY)
  region_shelters.each do |start|
    queue = [[start, 0]]
    region_dist[start] = 0
    until queue.empty?
      pos, steps = queue.shift
      x, y = pos

      if @map[r][y][x] == '@'
        region_steps += steps
      end

      nsteps = steps + 1
      NEIGHBOURS.each do |dx, dy|
        nx = x + dx
        ny = y + dy
        next if @map[r][ny][nx] == '#'
        npos = [nx, ny]
        next if region_dist.has_key?(npos)
        region_dist[npos] = nsteps
        queue << [npos, nsteps]
      end
    end
  end
  @steps_individual << region_steps
  @dist_to_shelter << region_dist
end

puts "Product of instructions to shelter per region: #{@steps_individual.inject(&:*)}"

# Part 2
print "Broadcasting..."
@steps_broadcast = []
@robots.each_with_index do |region_robots, r|
  region_dist = @dist_to_shelter[r]
  queue = PriorityQueue.new
  queue.push([region_robots, 0], 0)
  cost = Hash.new(Float::INFINITY)
  cost[region_robots] = region_robots.map { |start| region_dist[start] }.max
  until queue.empty?
    current, steps = queue.pop

    if current.all? { |pos| region_dist[pos] == 0 }
      @steps_broadcast << steps
      break
    end

    nsteps = steps + 1
    NEIGHBOURS.each do |dx, dy|
      change = false
      npos = []
      current.each do |x, y|
        nx = x + dx
        ny = y + dy
        if @map[r][ny][nx] == '#'
          npos << [x, y]
        else
          change = true
          npos << [nx, ny]
        end
      end
      next unless change
      ncost = nsteps + npos.map { |pos| region_dist[pos] }.max
      next if cost[npos] < ncost
      cost[npos] = ncost
      queue.push([npos, nsteps], ncost)
    end
  end
  print "#{((r+1)*100.0/@robots.length).round}%..."
end
puts

puts "Product of instructions to shelter per region in broadcast mode: #{@steps_broadcast.inject(&:*)}"
