# frozen_string_literal: true

# Advent of Code 2025 - Day 2
INPUT = File.read('02_input.txt').split(',')

def chained_ranges(input = INPUT)
  input.map { |pair| Range.new(*pair.split('-')) }
       .reduce { |chain, range| chain.chain(range) }
end

def part1(input = INPUT)
  chained_ranges(input).sum do |id|
    id[...id.size / 2] == id[id.size / 2..] ? id.to_i : 0
  end
end

puts "Part 1: #{part1}"

def part2(input = INPUT)
  chained_ranges(input).sum do |id|
    (id + id)[1..-2].include?(id) ? id.to_i : 0
  end
end

puts "Part 2: #{part2}"
