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

def get_password(offset = 0)
  pw = ''
  seed_length = @seed.length
  start = @start + offset
  (start...(start + @length)).each do |pos|
    while pos > seed_length
      left = pos - seed_length
      step = Math.sqrt(2 * left).round
      pos = step * (step + 3) / 2 - left
    end
    pw << @seed[pos - 1]
  end
  return pw
end

# Part 1
puts "Password: #{get_password}"

# Part 2
puts "Password (new start): #{get_password(100000000000000)}"
