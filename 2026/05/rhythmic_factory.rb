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
@reachable = Set[0]
queue1 = [[0, 3]]
queue2 = []  # Forward to part 2
until queue1.empty?
  num, left = queue1.shift
  new_left = left - 1
  @buttons.each do |btn|
    new_num = push_button(btn, num)
    next if @reachable.include?(new_num)
    @reachable << new_num
    if new_left > 0
      queue1 << [new_num, new_left]
    else
      queue2 << new_num
    end
  end
end
puts "Sum of reachable numbers in three steps: #{@reachable.sum}"

# Part 2
until queue2.empty?
  num = queue2.shift
  @buttons.each do |next_btn|
    new_num = push_button(next_btn, num)
    next if @reachable.include?(new_num)
    next if new_num.to_s.length > 4
    @reachable << new_num
    queue2 << new_num
  end
end
puts "Sum of reachable numbers (max 4 digits): #{@reachable.sum}"
