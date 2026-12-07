require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
#file = 'example1'

@equations = []
File.read(file).rstrip.split("\n").each do |line|
  case line
  when /\A([A-Z]+) is at (\d+),(\d+)\z/
    @equations << {
      0 => Complex(
        Regexp.last_match(2).to_i,
        Regexp.last_match(3).to_i,
      ),
      Regexp.last_match(1).to_sym => 1
    }
  when /\A([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)\z/
    @equations << {
      0 => Complex(
        Regexp.last_match(2).to_i,
        Regexp.last_match(3).to_i,
      ),
      Regexp.last_match(1).to_sym => 1,
      Regexp.last_match(4).to_sym => -1,
    }
  when /\A([A-Z]+) is between ([A-Z]+) and ([A-Z]+)\z/
    @equations << {
      0 => 0,
      Regexp.last_match(1).to_sym => 2,
      Regexp.last_match(2).to_sym => -1,
      Regexp.last_match(3).to_sym => -1,
    }
  else
    raise "Malformed line: '#{line}'"
  end
end

# Gaussian elimination
@result = {}
epsilon = 1e-100
@equations.each do |row|
  pos, val = row.find { |k, v| k != 0 and v.abs > epsilon }
  next if pos.nil?
  row.transform_values! { |v| v / val.to_f }
  @equations.each do |other|
    next if other == row
    other_val = other[pos] || 0
    next if other_val.abs <= epsilon
    row.each_key do |k|
      other[k] = (other[k] || 0) - other_val * row[k]
    end
  end
  @result[pos] = row
end

# Part 1
shovel = @result[:SHOVEL][0]
puts "SHOVEL is at #{shovel.real.to_i},#{shovel.imag.to_i}"

# Part 2
x = @result[:X][0]
puts "X is at #{x.real.to_i},#{x.imag.to_i}"
