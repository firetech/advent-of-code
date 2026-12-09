require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
#file = 'example1'
#file = 'example2'
#file = 'example3'

@map = File.read(file).rstrip.split("\n").map(&:chars)
@width = @map.first.length
@height = @map.length

# This works for negative coordinates, BUT ONLY if they're only ever used as
# delta values.
# I.e.
#   to_pos(3, 4) + to_pos(-2, -3) == to_pos(1, 1)
# but
#   from_pos(to_pos(-2, -3)) != [-2, -3]
@y_bits = Math.log2(@height-1).floor + 1
@y_mask = (1 << @y_bits) - 1
def to_pos(x, y)
  return (x << @y_bits) + y
end
def from_pos(pos)
  return pos >> @y_bits, pos & @y_mask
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
      dirs = ALL_DIRS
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
        nconns = @connections[npos]
        if nconns.nil? or not nconns.include?(pos)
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

def print_time
  print_time = 0
  @connections.each do |pos, conns|
    next if conns.count != 2

    x, y = from_pos(pos)
    cost =
      case conns.map { |c| c - pos }
      when UP_DOWN
        2  # |
      when LEFT_RIGHT
        3  # -
      when DOWN_RIGHT
        5  # F
      when DOWN_LEFT
        7  # 7
      when UP_RIGHT
        11  # L
      when UP_LEFT
        13  # J
      end
    print_time += cost * (1 + y + x*1000)
  end
  return print_time
end

# Part 1
deduce
puts "Print time of board with deducible traces: #{print_time}"

# Part 2
deduce(true)
puts "Print time of full board: #{print_time}"
