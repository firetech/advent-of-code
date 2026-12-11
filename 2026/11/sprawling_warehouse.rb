require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
#file = 'example1'

# The input is valid Ruby, but eval is risky and we'll need this for part 2
@instructions = File.read(file).split("\n").map do |line|
  case line
  when /\Aacc = acc \+ (-?\d+)\z/
    [:add, Regexp.last_match(1).to_i]
  when /\Aacc = acc \+ (-?\d+) if acc (<|>) (-?\d+)\z/
    [:add, Regexp.last_match(1).to_i, Regexp.last_match(2).to_sym, Regexp.last_match(3).to_i]
  when /\Aacc = (-?\d+) - acc\z/
    [:sub, Regexp.last_match(1).to_i]
  when /\Aacc = (-?\d+) - acc if acc (<|>) (-?\d+)\z/
    [:sub, Regexp.last_match(1).to_i, Regexp.last_match(2).to_sym, Regexp.last_match(3).to_i]
  else
    raise "Malformed line: '#{line}'"
  end
end

# Part 1
acc = 2026
@instructions.each do |instr|
  if instr.length == 4
    next unless acc.send(instr[2], instr[3])
  end
  case instr.first
  when :add
    acc += instr[1]
  when :sub
    acc = instr[1] - acc
  end
end
puts "Location ID for item 2026: #{acc}"

# Part 2
MIN = 0
MAX = 1
def merge(ranges)
  # Logic borrowed from 2025/05 :)
  merged = []
  last_range = nil
  ranges.sort_by(&:first).each do |r|
    if not last_range.nil? and last_range[MAX]+1 >= r[MIN]
      last_range[MAX] = [last_range[MAX], r[MAX]].max
    else
      merged << r
      last_range = r
    end
  end
  return merged
end

INFINITY = 10**25
ranges = [[2026, 2026]]
# Work backwards, finding all ranges that give the desired output.
@instructions.reverse_each do |op, val, test, test_val|
  low_bound = -INFINITY
  high_bound = INFINITY
  case test
  when :<
    high_bound = test_val - 1
  when :>
    low_bound = test_val + 1
  end
  new_ranges = []
  ranges.each do |min, max|
    case op
    when :add
      new_min = min - val
      new_max = max - val
    when :sub
      new_min = val - max
      new_max = val - min
    end
    new_low = [new_min, low_bound].max
    new_high = [new_max, high_bound].min
    new_ranges << [new_low, new_high] if new_low <= new_high
    case test
    when :<
      test_low = [min, test_val].max
      new_ranges << [test_low, max] if test_low <= max
    when :>
      test_high = [max, test_val].min
      new_ranges << [min, test_high] if test_high >= min
    end
  end
  ranges = merge(new_ranges)
end
puts "Number of locations for 2026: #{ranges.sum { |min, max| max - min + 1 }}"
