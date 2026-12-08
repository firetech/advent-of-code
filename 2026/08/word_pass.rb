require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
#file = 'example1'

File.read(file).rstrip.split("\n").each do |line|
  case line
  when /\ASeed: ([a-z]+)\z/
    @seed = Regexp.last_match(1)
  when /\APassword start: (\d+)\z/
    @start = Regexp.last_match(1).to_i
  when /\APassword length: (\d+)\z/
    @length = Regexp.last_match(1).to_i
  else
    raise "Malformed line: '#{line}'"
  end
end
raise "Missing data" if @seed.nil? or @start.nil? or @length.nil?

# Part 1
iter = 1
until @seed.length >= @start + @length
  @seed << @seed[iter-1, iter].reverse
  iter += 1
end
puts "Password: #{@seed[@start-1, @length]}"

