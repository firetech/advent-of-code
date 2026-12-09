require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
#file = 'example1'
#file = 'example2'
#file = 'example3'

@map = File.read(file).rstrip.split("\n").map(&:chars)
@width = @map.first.length
@height = @map.length

@y_bits = Math.log2(@height-1).floor + 1
@y_mask = (1 << @y_bits) - 1
def to_pos(x, y)
  return (x << @y_bits) + y
end

UP = to_pos(0, -1)
LEFT = to_pos(-1, 0)
RIGHT = to_pos(1, 0)
DOWN = to_pos(0, 1)

UP_DOWN = [UP, DOWN].sort  # |
LEFT_RIGHT = [LEFT, RIGHT].sort  # -
DOWN_RIGHT = [DOWN, RIGHT].sort  # F
DOWN_LEFT = [DOWN, LEFT].sort  # 7
UP_RIGHT = [UP, RIGHT].sort  # L
UP_LEFT = [UP, LEFT].sort  # J
ALL_DIRS = [UP, LEFT, RIGHT, DOWN].sort

@connections = {}
@map.each_with_index do |line, y|
  line.each_with_index do |char, x|
    dirs = nil
    case char
    when '#'
      # do nothing
    when '.'
      dirs = ALL_DIRS.clone
    when '|'
      dirs = UP_DOWN
    when '-'
      dirs = LEFT_RIGHT
    when 'F'
      dirs = DOWN_RIGHT
    when '7'
      dirs = DOWN_LEFT
    when 'L'
      dirs = UP_RIGHT
    when 'J'
      dirs = UP_LEFT
    else
      raise "Unknown map char: '#{char}'"
    end
    unless dirs.nil?
      pos = to_pos(x, y)
      @connections[pos] = dirs.map { |d| pos + d }
    end
  end
end

def conns_locked?(num_conns)
  raise "Ehm?" if num_conns < 2
  return num_conns == 2
end

def deduce(full = false)
  begin
    changed = false
    @connections.each_key do |pos|
      conns = @connections[pos]
      num_conns = conns.length
      next if conns_locked?(num_conns)
      conns.filter! do |npos|
        if not (@connections[npos] || []).include?(pos)
          changed = true
          num_conns -= 1
          false
        else
          true
        end
      end
      next if conns_locked?(num_conns)
      locked_conns = conns.filter { |npos| conns_locked?(@connections[npos].length) }
      if locked_conns.length == 2
        @connections[pos] = locked_conns
        changed = true
      elsif full and locked_conns.length == 1
        # Try to walk the loop
        current_pos = pos
        next_pos = locked_conns.first
        count = 2
        while @connections[next_pos].length == 2
          prev_pos = current_pos
          current_pos = next_pos
          next_pos = @connections[current_pos].find { |p| p != prev_pos }
          count += 1
        end
        if count < @connections.count
          conns.filter! do |npos|
            if npos == next_pos
              changed = true
              false
            else
              true
            end
          end
        end
      end
    end
  end while changed
end

def cost_of(pos)
  connections = @connections[pos]
  return 0 if connections.nil? or connections.count != 2

  case connections.map { |c| c - pos }
  when UP_DOWN
    return 2  # |
  when LEFT_RIGHT
    return 3  # -
  when DOWN_RIGHT
    return 5  # F
  when DOWN_LEFT
    return 7  # 7
  when UP_RIGHT
    return 11  # L
  when UP_LEFT
    return 13  # J
  end
end

def print_time
  print_time = 0
  0.upto(@height-1).each do |y|
    0.upto(@width-1).each do |x|
      pos = to_pos(x, y)
      print_time += cost_of(pos) * (1 + y + x*1000)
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
