require 'set'
require_relative '../../lib/aoc'

file = ARGV[0] || AOC.input_file()
#file = 'example1'

@buttons = []
File.read(file).rstrip.split(" ").each do |btn_in|
  case btn_in
  when /\A\[(\d)\]\z/
    @buttons << [:append, Regexp.last_match(1).to_i]
  when /\A\[\*(\d)\]\z/
    @buttons << [:mul, Regexp.last_match(1).to_i]
  when /\A\[\/(\d)\]\z/
    @buttons << [:div, Regexp.last_match(1).to_i]
  when /\A\[(\d)->(\d)\]\z/
    @buttons << [:replace, Regexp.last_match(1).to_i, Regexp.last_match(2).to_i]
  when /\A\[oct\]\z/
    @buttons << [:octal]
  when /\A\[bksp\]\z/
    @buttons << [:backspace]
  else
    raise "Malformed button: '#{btn_in}'"
  end
end

def push_button(btn, num)
  case btn[0]
  when :append
    return num * 10 + btn[1]
  when :mul
    return num * btn[1]
  when :div
    return num / btn[1]
  when :replace
    return num.to_s.gsub(btn[1].to_s, btn[2].to_s).to_i
  when :octal
    return num.to_s(8).to_i
  when :backspace
    return (num / 10).to_i
  else
    raise "Unknown button: #{btn}"
  end
end

# Part 1
@reachable1 = Set[0]
queue = @buttons.map { |btn| [btn, 0, 1] }
until queue.empty?
  btn, num, depth = queue.shift
  new_num = push_button(btn, num)
  next if @reachable1.include?(new_num)
  @reachable1 << new_num
  if depth < 3
    @buttons.each do |next_btn|
      queue << [next_btn, new_num, depth + 1]
    end
  end
end
puts "Sum of reachable numbers in three steps: #{@reachable1.sum}"

# Part 2
@reachable2 = Set[0]
queue = [0]
until queue.empty?
  num = queue.shift
  @buttons.each do |next_btn|
    new_num = push_button(next_btn, num)
    next if new_num.digits.length > 4
    next if @reachable2.include?(new_num)
    @reachable2 << new_num
    queue << new_num
  end
end
puts "Sum of reachable numbers (max 4 digits): #{@reachable2.sum}"
