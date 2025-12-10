# frozen_string_literal: true

# Advent of Code 2025 - Day 5 

RANGES, INGREDIENTS = File.read('05_input.txt').split("\n\n")
                          .map { _1.lines(chomp: true) }
                          .then do |ranges, ingredients|
                            [
                              ranges.map { |line| Range.new(*line.split('-').map(&:to_i)) },
                              ingredients.map(&:to_i)
                            ]
                          end

def part1(ranges = RANGES, ingredients = INGREDIENTS)
  ingredients.count do |ingredient|
    ranges.any? { |range| range.cover?(ingredient) }
  end
end

puts "Part 1: #{part1}"

def part2(ranges = RANGES)
  sorted = ranges.sort_by(&:begin)
  sorted.each_with_object([]) do |range, merged|
    if merged&.last&.overlap?(range)
      merged[-1] = Range.new(merged.last.begin, [merged.last.end, range.end].max)
    else
      merged << range
    end
  end.sum(&:size)
end

puts "Part 2: #{part2}"
