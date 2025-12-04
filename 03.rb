# frozen_string_literal: true

# Advent of Code 2025 - Day 3
INPUT = File.readlines('03_input.txt', chomp: true)
TEST_INPUT = <<~END_DATA
  987654321111111
  811111111111119
  234234234234278
  818181911112111
END_DATA

def part1(input = INPUT)
  input.sum do |line|
    ('00'..'99').reverse_each.find do |num|
      line =~ /#{num[0]}.*#{num[1]}/
    end.to_i || 0
  end
end

raise("Part 1 test failed with value: #{part1(TEST_INPUT.lines)}") unless part1(TEST_INPUT.lines) == 357

puts "Part 1: #{part1}"

def part2(input = INPUT)
  input.sum(&method(:largest_sequence))
end

def largest_sequence(string)
  string.each_char.with_index.each_with_object(Array.new(12, nil)) do |(char, idx), window|
    pos = (0..11).find do |i|
      next false unless 12 - i <= string.size - idx

      window[i].nil? || window[i] < char
    end
    next unless pos

    window[pos..] = char
  end.join.to_i
end

def assert(expected, actual)
  raise("Expected #{expected.inspect}, got #{actual.inspect}") unless expected == actual
end

TEST_INPUT.lines.zip(%w[987654321111 811111111119 434234234278 888911112111].map(&:to_i)).each do |(line, expected)|
  assert(expected, largest_sequence(line.strip))
end

puts "Part 2: #{part2}"
