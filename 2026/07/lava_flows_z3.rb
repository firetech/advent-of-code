require 'z3'
require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
#file = 'example1'

@solver = Z3::Solver.new
@vars = {}
def get_vars(node)
  unless @vars.has_key?(node)
    @vars[node] = [Z3.Real("#{node}_x"), Z3.Real("#{node}_y")]
  end
  return @vars[node]
end

File.read(file).rstrip.split("\n").each do |line|
  case line
  when /\A([A-Z]+) is at (\d+),(\d+)\z/
    x, y = get_vars(Regexp.last_match(1).to_sym)
    @solver.assert(x == Regexp.last_match(2).to_i)
    @solver.assert(y == Regexp.last_match(3).to_i)
  when /\A([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)\z/
    x, y = get_vars(Regexp.last_match(1).to_sym)
    ref_x, ref_y = get_vars(Regexp.last_match(4).to_sym)
    @solver.assert(x == ref_x + Regexp.last_match(2).to_i)
    @solver.assert(y == ref_y + Regexp.last_match(3).to_i)
  when /\A([A-Z]+) is between ([A-Z]+) and ([A-Z]+)\z/
    x, y = get_vars(Regexp.last_match(1).to_sym)
    a_x, a_y = get_vars(Regexp.last_match(2).to_sym)
    b_x, b_y = get_vars(Regexp.last_match(3).to_sym)
    @solver.assert(x == a_x + (b_x - a_x) / 2.0)
    @solver.assert(y == a_y + (b_y - a_y) / 2.0)
  else
    raise "Malformed line: '#{line}'"
  end
end

raise "Unsatisfiable?!" unless @solver.satisfiable?

# Part 1
shovel_x, shovel_y = get_vars(:SHOVEL)
puts "SHOVEL is at #{@solver.model[shovel_x]},#{@solver.model[shovel_y]}"

# Part 2
x_x, x_y = get_vars(:X)
puts "X is at #{@solver.model[x_x]},#{@solver.model[x_y]}"
