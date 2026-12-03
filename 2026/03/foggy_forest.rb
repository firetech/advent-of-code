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
  line.chars.each_with_index do |char, x|
    @width = x + 1 if x >= @width
    @map[[x, y]] = true if char == '#'
  end
end

# Part 1
@squares1 = 0
@map.each_key do |(x, y)|
  delta = 1
  while x + delta < @width and y + delta < @height
    if @map[[x + delta, y]] and @map[[x, y + delta]] and @map[[x + delta, y + delta]]
      @squares1 += 1
    end
    delta += 1
  end
end
puts "Number of squares: #{@squares1}"

# Part 2
@squares2 = 0
@map.each_key do |(x, y)|
  dx = 1
  while x + dx < @width
    dy = 0
    while y + dy < @height
      if @map[[x + dx, y + dy]] and
          @map[[x + dx - dy, y + dy + dx]] and
          @map[[x - dy, y + dx]]
        @squares2 += 1
      end
      dy += 1
    end
    dx += 1
  end
end
puts "Number of squares (any rotation): #{@squares2}"
