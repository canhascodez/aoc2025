# frozen_string_literal: true

# Advent of Code 2025 - Day 1
INPUT = File.readlines('01_input.txt', chomp: true)

PARSER = /\A(?<direction>[LR])(?<steps>\d+)\z/.freeze

TEST_INPUT = %w[L68 L30 R48 L5 R60 L55 L1 L99 R14 L82].freeze

def parse(input, &block)
  input.map do |e|
    match = PARSER.match(e)
    block.call([match[:direction], match[:steps].to_i])
  end
end

def steps(input = INPUT)
  parse(input) do |(direction, step_count)|
    step_count * (direction == 'L' ? -1 : 1)
  end
end

def part1(input = INPUT)
  steps(input).reduce([50, 0]) do |(sum, zero_count), step|
    newstep = (sum + step) % 100
    [newstep, zero_count + (newstep.zero? ? 1 : 0)]
  end.last
end

test_result = part1(TEST_INPUT)
raise("Part 1 test failed with value: #{test_result}") unless test_result == 3

puts "Part 1: #{part1}"

def part2(input = INPUT)
  steps(input).reduce([50, 0]) do |(sum, zero_count), step|
    temp = sum + step
    crossings = case step
                when ..-1 then sum.div(100) - temp.div(100)
                when 0 then 0
                when 1.. then (temp - 1).div(100) - (sum - 1).div(100)
                end
    [temp % 100, zero_count + crossings]
  end.last
end

puts "Part 2: #{part2}" # 6027