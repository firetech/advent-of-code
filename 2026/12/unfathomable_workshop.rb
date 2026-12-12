require_relative '../../lib/aoc'
require_relative '../../lib/priority_queue'
require_relative '../../lib/multicore'

file = ARGV[0] || AOC.input_file()
#file = 'example1'

NEIGHBOURS = {
  bottom: [ 0,  1],
  right:  [ 1,  0],
  left:   [-1,  0],
  top:    [ 0, -1],
}
OPPOSITE = {
  top: :bottom,
  left: :right,
  right: :left,
  bottom: :top,
}

def bfs(map)
  width = map.first.length
  height = map.length
  sides = {
    [map.first.index('.'), 0] => :top,
    [0, map.map(&:first).index('.')] => :left,
    [width-1, map.map(&:last).index('.')] => :right,
    [map.last.index('.'), height-1] => :bottom,
  }
  result = {}
  sides.each do |start, side|
    queue = [start]
    dist = { start => 0 }
    until queue.empty?
      pos = queue.shift
      x, y = pos
      ndist = dist[pos] + 1
      NEIGHBOURS.each_value do |dx, dy|
        nx = x + dx
        next unless nx.between?(0, width-1)
        ny = y + dy
        next unless ny.between?(0, height-1)
        next if map[ny][nx] != '.'
        npos = [nx, ny]
        next if dist.has_key?(npos)
        dist[npos] = ndist
        queue << npos
      end
    end
    this_result = {}
    sides.each do |end_pos, other_side|
      next unless other_side != side and dist.has_key?(end_pos)
      this_result[other_side] = dist[end_pos]
    end
    result[side] = this_result
  end
  return result
end

@template = {}
@cost = {}
File.read(file).rstrip.split("\n\n\n").each do |room_in|
  header, recursive_in, mundane_in = room_in.split("\n\n")
  raise "Malformed header: '#{header}'" unless header =~ /\ARoom "([[:alnum:]])":\z/
  room = Regexp.last_match(1)
  @template[room] = recursive_in.split("\n").map(&:chars)
  @cost[room] = bfs(mundane_in.split("\n").map(&:chars))
end

def walk(template, cost, starts)
  width = template.first.length
  height = template.length
  queue = PriorityQueue.new
  best_cost = Hash.new(Float::INFINITY)
  starts.each do |start|
    queue.push(start, 0)
    best_cost[start] = 0
  end

  until queue.empty?
    pos = queue.pop
    x, y, side = pos
    this_cost = best_cost[pos]

    cost[template[y][x]][side].each do |to_side, dist|
      npos = [x, y, to_side]
      ncost = this_cost + dist
      next if ncost >= best_cost[npos]
      best_cost[npos] = ncost
      queue.push(npos, ncost)
    end

    dx, dy = NEIGHBOURS[side]
    nx = x + dx
    next unless nx.between?(0, width-1)
    ny = y + dy
    next unless ny.between?(0, height-1)
    npos = [nx, ny, OPPOSITE[side]]
    ncost = this_cost + 1
    next if ncost >= best_cost[npos]
    best_cost[npos] = ncost
    queue.push(npos, ncost)
  end

  return best_cost
end

def recurse(template, cost)
  width = template.first.length
  height = template.length
  sides = {
    [width / 2, 0] => :top,
    [0, height / 2] => :left,
    [width-1, height / 2] => :right,
    [width / 2, height-1] => :bottom,
  }
  result = {}
  sides.each do |pos, side|
    x, y = pos
    best_cost = walk(template, cost, [[x, y, side]])
    this_result = {}
    sides.each do |end_pos, other_side|
      ex, ey = end_pos
      end_key = [ex, ey, other_side]
      next unless other_side != side and best_cost.has_key?(end_key)
      this_result[other_side] = best_cost[end_key]
    end
    result[side] = this_result
  end
  return result
end

RECURSION_LEVEL = 8

# Recurse the rooms to the expected level
cost = @cost
stop = nil
begin
  input, output, stop, nrunners = Multicore.run(-@template.size / 3) do |worker_in, worker_out|
    until (keys, cost = worker_in[]).nil?
      runner_cost = {}
      keys.each do |room|
        runner_cost[room] = recurse(@template[room], cost)
      end
      worker_out[runner_cost]
    end
  end
  template_slice = (@template.size / nrunners.to_f).ceil
  template_keys = @template.keys
  RECURSION_LEVEL.times do
    template_keys.each_slice(template_slice) do |keys|
      input << [keys, cost]
    end
    new_cost = {}
    (@template.size / template_slice.to_f).ceil.times do
      runner_cost = output.pop
      new_cost.merge!(runner_cost)
    end
    cost = new_cost
  end
ensure
  stop[] unless stop.nil?
end

# Find the final step total
workshop = @template["T"]
width = workshop.first.length
height = workshop.length
best_cost = walk(workshop, cost, (0...height).map { |y| [0, y, :left] })
best_cost.filter! { |(x, _y, side), _dist| x == width-1 and side == :right }

puts "Best path through workshop: #{best_cost.values.min}"

