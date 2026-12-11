require_relative '../../lib/aoc'
require_relative '../../lib/priority_queue'

file = ARGV[0] || AOC.input_file()
#file = 'example1'

input = File.read(file).rstrip.split("\n\n").map { |r| r.split("\n").map(&:chars) }
@max_height = input.map(&:length).max

# This works for negative coordinates, BUT ONLY if they're only ever used as
# delta values.
# I.e.
#   to_pos(3, 4) + to_pos(-2, -3) == to_pos(1, 1)
# but
#   from_pos(to_pos(-2, -3)) != [-2, -3]
@y_bits = Math.log2(@max_height).floor + 1
def to_pos(x, y)
  return (x << @y_bits) + y
end
#@y_mask = (1 << @y_bits) - 1
#def from_pos(pos)
#  return pos >> @y_bits, pos & @y_mask
#end

ROBOT = 1
SHELTER = 2
FREE = 3
MAP_MAP = {
  '@' => ROBOT,
  'S' => SHELTER,
  '.' => FREE,
}

@map = []
@robots = []
@shelters = []
input.each do |region|
  region_map = {}
  region_robots = []
  region_shelters = []
  region.each_with_index do |line, y|
    line.each_with_index do |char, x|
      pos = to_pos(x, y)
      region_map[pos] = MAP_MAP[char] unless char == '#'
      region_robots << pos if char == '@'
      region_shelters << pos if char == 'S'
    end
  end
  @map << region_map
  @robots << region_robots
  @shelters << region_shelters
end


NEIGHBOURS = [
  to_pos( 1,  0),  # Right
  to_pos( 0,  1),  # Down
  to_pos(-1,  0),  # Left
  to_pos( 0, -1),  # Up
]

# Part 1
@steps_individual = []
@dist_to_shelter = []
@moves = []
# Do part 1 in reverse (shelters to robots) to prepare for part 2
@shelters.each_with_index do |region_shelters, r|
  region_map = @map[r]
  region_moves = []
  region_steps = 0
  region_dist = []
  queue = []
  region_shelters.each do |start|
    queue << [start, 0]
    region_dist[start] = 0
  end
  until queue.empty?
    pos, steps = queue.shift

    if region_map[pos] == ROBOT
      region_steps += steps
    end

    nsteps = steps + 1
    this_moves = Hash.new(pos)
    NEIGHBOURS.each do |dpos|
      npos = pos + dpos
      next if region_map[npos].nil?
      this_moves[dpos] = npos
      next unless region_dist[npos].nil?
      region_dist[npos] = nsteps
      queue << [npos, nsteps]
    end
    region_moves[pos] = this_moves
  end
  @steps_individual << region_steps
  @dist_to_shelter << region_dist
  @moves << region_moves
end

puts "Product of instructions to shelter per region: #{@steps_individual.inject(&:*)}"

# Part 2
print "Broadcasting..."
@steps_broadcast = []
@robots.each_with_index do |region_robots, r|
  region_dist = @dist_to_shelter[r]
  region_moves = @moves[r]
  start_hash = region_robots.hash
  robots = { start_hash => region_robots }
  queue = PriorityQueue.new
  queue.push([start_hash, 0], 0)
  cost = Hash.new(Float::INFINITY)
  cost[start_hash] = region_robots.map { |start| region_dist[start] }.max
  until queue.empty?
    current_hash, steps = queue.pop
    current = robots[current_hash]

    if current.all? { |pos| region_dist[pos] == 0 }
      @steps_broadcast << steps
      break
    end

    nsteps = steps + 1
    NEIGHBOURS.each do |dpos|
      ncurrent = []
      max_dist = 0
      current.each do |pos|
        npos = region_moves[pos][dpos]
        ncurrent << npos
        ndist = region_dist[npos]
        max_dist = ndist if ndist > max_dist
      end
      ncurrent_hash = ncurrent.hash
      next if ncurrent_hash == current_hash
      ncost = nsteps + max_dist
      next if cost[ncurrent_hash] <= ncost
      robots[ncurrent_hash] = ncurrent
      cost[ncurrent_hash] = ncost
      queue.push([ncurrent_hash, nsteps], ncost)
    end
  end
  print "#{((r+1)*100.0/@robots.length).round}%..."
end
puts

puts "Product of instructions to shelter per region in broadcast mode: #{@steps_broadcast.inject(&:*)}"
