# frozen_string_literal: true

# Advent of Code 2025 - Day 7
 
INPUT = File.readlines('07_input.txt', chomp: true)

def part1(input = INPUT.dup)
  splits = 0
  line_size = input[0].size
  lines = input - [input[1]]
  lines.reduce(Array.new(line_size, false)) do |acc, line|
    new_line = Array.new(line_size, false)
    line.chars.each_with_index do |char, idx|
      if char == '^' && acc[idx]
        splits += 1
        new_line[idx] = false
        new_line[idx.pred] = true if idx.positive?
        new_line[idx.succ] = true if idx.succ < line_size.pred
      else
        new_line[idx] = (char == 'S' || acc[idx] | new_line[idx])
      end
    end
    new_line
  end
  splits
end

TEST_INPUT = <<~END_DATA.lines(chomp: true)
  .......S.......
  ...............
  .......^.......
  ...............
  ......^.^......
  ...............
  .....^.^.^.....
  ...............
  ....^.^...^....
  ...............
  ...^.^...^.^...
  ...............
  ..^...^.....^..
  ...............
  .^.^.^.^.^...^.
  ...............
END_DATA
result1 = part1(TEST_INPUT)
raise("Part 1 test failed with value: #{result1}") unless result1 == 21

puts "Part 1: #{part1}"

def part2(input = INPUT.dup)
  line_size = input[0].size
  lines = input - [input[1]]
  lines.reduce(Array.new(line_size, 0)) do |acc, line|
    new_line = Array.new(line_size, 0)
    line.chars.each_with_index do |char, idx|
      if char == '^' && acc[idx].positive?
        new_line[idx] = 0
        new_line[idx.pred] += acc[idx] if idx.positive?
        new_line[idx.succ] += acc[idx] if idx.succ <= line_size.pred
      elsif char == 'S'
        new_line[idx] += 1
      else
        new_line[idx] += acc[idx]
      end
    end
    new_line.tap { pp _1 }
  end.sum
end
result2 = part2(TEST_INPUT)
raise("Part 2 test failed with value: #{result2}") unless result2 == 40

puts "Part 2: #{part2}"
