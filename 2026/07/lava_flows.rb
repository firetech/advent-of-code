require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
#file = 'example1'

@known = {}
@unknown = {}
File.read(file).rstrip.split("\n").each do |line|
  case line
  when /\A([A-Z]+) is at (\d+),(\d+)\z/
    @known[Regexp.last_match(1).to_sym] = [
      Regexp.last_match(2).to_i,
      Regexp.last_match(3).to_i,
    ]
  when /\A([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)\z/
    @unknown[Regexp.last_match(1).to_sym] = [
      [Regexp.last_match(4).to_sym],
      :delta,
      Regexp.last_match(2).to_i,
      Regexp.last_match(3).to_i,
    ]
  when /\A([A-Z]+) is between ([A-Z]+) and ([A-Z]+)\z/
    @unknown[Regexp.last_match(1).to_sym] = [
      [
        Regexp.last_match(2).to_sym,
        Regexp.last_match(3).to_sym,
      ],
      :between,
    ]
  else
    raise "Malformed line: '#{line}'"
  end
end

def find_loc(target)
  until @known.has_key?(target)
    @unknown.each_key do |loc|
      req, type, *data = @unknown[loc]
      if req.all? { |rloc| @known.has_key?(rloc) }
        case type
        when :delta
          bx, by = @known[req.first]
          dx, dy = data
          @known[loc] = [bx+dx, by+dy]
        when :between
          x1, y1 = @known[req.first]
          x2, y2 = @known[req.last]
          @known[loc] = [
            x1 + (x2-x1)/2,
            y1 + (y2-y1)/2,
          ]
        end
        @unknown.delete(loc)
      end
    end
  end
  return @known[target].join(',')
end

# Part 1
puts "SHOVEL is at #{find_loc(:SHOVEL)}"
