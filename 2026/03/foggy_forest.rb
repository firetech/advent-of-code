require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
#file = 'example1'
#file = 'example2'
#file = 'example3'
#file = 'example4'

@map = Hash.new(false)
@width = 0
@height = 0
File.read(file).rstrip.split("\n").each_with_index do |line, y|
  @height = y + 1 if y >= @height
  line.each_char.with_index do |char, x|
    @width = x + 1 if x >= @width
    @map[[x, y]] = true if char == '#'
  end
end

@squares1 = 0 # Part 1
@squares2 = 0 # Part 2
@map.each_key do |(x1, y1)| # Top left corner
  @map.each_key do |(x2, y2)| # Top right corner
    next if x1 >= x2 or y1 > y2
    dx = x2 - x1
    dy = y2 - y1
    if @map[[x1 - dy, y1 + dx]] and # Bottom left corner
        @map[[x2 - dy, y2 + dx]] # Bottom right corner
      @squares1 += 1 if dy == 0
      @squares2 += 1
    end
  end
end

# Part 1
puts "Number of squares: #{@squares1}"

# Part 2
puts "Number of squares (any rotation): #{@squares2}"
