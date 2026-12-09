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

@connections = {}
@map.each_with_index do |line, y|
  line.each_with_index do |char, x|
    pos = to_pos(x, y)
    case char
    when '#'
      # do nothing
    when '.'
      @connections[pos] = { pos+UP => true, pos+LEFT => true, pos+RIGHT => true, pos+DOWN => true }
    when '|'
      @connections[pos] = { pos+UP => true, pos+DOWN => true }
    when '-'
      @connections[pos] = { pos+LEFT => true, pos+RIGHT => true }
    when 'F'
      @connections[pos] = { pos+DOWN => true, pos+RIGHT => true }
    when '7'
      @connections[pos] = { pos+DOWN => true, pos+LEFT => true }
    when 'L'
      @connections[pos] = { pos+UP => true, pos+RIGHT => true }
    when 'J'
      @connections[pos] = { pos+UP => true, pos+LEFT => true }
    else
      raise "Unknown map char: '#{char}'"
    end
  end
end

def deduce(full = false)
  begin
    changed = false
    @connections.each_key do |pos|
      conns = @connections[pos]
      conns.each_key do |npos|
        if not @connections.has_key?(npos) or not @connections[npos].include?(pos)
          conns.delete(npos)
          changed = true
        end
      end
      locked_conns = conns.keys.filter { |c| @connections[c].count == 2 }.to_set
      if locked_conns.count == 2
        conns.each_key do |npos|
          if not locked_conns.include?(npos)
            conns.delete(npos)
            changed = true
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
          next_pos = @connections[current_pos].keys.find { |p| p != prev_pos }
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

def cost_of(pos)
  connections = @connections[pos]
  return 0 if connections.nil? or connections.count != 2

  case connections.keys.map { |c| c - pos }.sort
  when [UP, DOWN]
    return 2  # |
  when [LEFT, RIGHT]
    return 3  # -
  when [DOWN, RIGHT]
    return 5  # F
  when [LEFT, DOWN]
    return 7  # 7
  when [UP, RIGHT]
    return 11  # L
  when [LEFT, UP]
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
