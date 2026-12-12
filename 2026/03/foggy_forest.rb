require_relative '../../lib/aoc'
require_relative '../../lib/multicore'

file = ARGV[0] || AOC.input_file()
#file = 'example1'
#file = 'example2'
#file = 'example3'
#file = 'example4'

input = File.read(file).rstrip.split("\n")
@width = input.first.length
@height = input.length
@map = Array.new(@height) { Array.new(@width, false) }
@trees = []
input.each_with_index do |line, y|
  line.each_char.with_index do |char, x|
    if char == '#'
      @map[y][x] = true
      @trees << [x, y]
    end
  end
end

@squares1 = 0  # Part 1
@squares2 = 0  # Part 2
stop = nil
begin
  input, output, stop, nrunners = Multicore.run(-@trees.length) do |worker_in, worker_out|
    squares1 = 0  # Part 1
    squares2 = 0  # Part 2
    indexes = worker_in[]
    indexes.each do |t|
      x1, y1 = @trees[t]  # Top left corner
      @trees.each do |x2, y2|  # Top right corner
        next if x1 >= x2 or y1 > y2
        dx = x2 - x1
        next if y1 + dx >= @height or y2 + dx >= @height
        dy = y2 - y1
        next if x1 < dy or x2 < dy
        if @map[y1 + dx][x1 - dy] and  # Bottom left corner
            @map[y2 + dx][x2 - dy]  # Bottom right corner
          squares1 += 1 if dy == 0  # Part 1
          squares2 += 1  # Part 2
        end
      end
    end
    worker_out[[squares1, squares2]]
  end
  tree_slice = (@trees.length / nrunners.to_f).ceil
  (0...@trees.length).each_slice(tree_slice) { |indexes| input << indexes }
  (@trees.length / tree_slice.to_f).ceil.times do
    squares1, squares2 = output.pop
    @squares1 += squares1
    @squares2 += squares2
  end
ensure
  stop[] unless stop.nil?
end

# Part 1
puts "Number of squares: #{@squares1}"

# Part 2
puts "Number of squares (any rotation): #{@squares2}"
