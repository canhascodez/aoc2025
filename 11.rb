# frozen_string_literal: true

# Advent of Code 2025 - Day 11
parser = lambda do |line|
  device, outputs = line.split(': ')
  [device, outputs.split]
end
INPUT = File.readlines('11_input.txt', chomp: true).map(&parser)
TEST_DATA = <<~END_DATA.lines(chomp: true).map(&parser)
  aaa: you hhh
  you: bbb ccc
  bbb: ddd eee
  ccc: ddd eee fff
  ddd: ggg
  eee: out
  fff: out
  ggg: out
  hhh: ccc fff iii
  iii: out
END_DATA

TEST_DATA_PART2 = <<~END_DATA.lines(chomp: true).map(&parser)
  svr: aaa bbb
  aaa: fft
  fft: ccc
  bbb: tty
  tty: ccc
  ccc: ddd eee
  ddd: hub
  hub: fff
  eee: dac
  dac: fff
  fff: ggg hhh
  ggg: out
  hhh: out
END_DATA

class ElevenPart1Solver
  START = 'you'.freeze
  TARGET = 'out'.freeze

  def initialize(input = INPUT.dup)
    @input = input.to_h
  end

  def solve
    count_paths(START, @input)
  end

  def count_paths(node, graph, memo = {})
    return 1 if node == TARGET
    return memo[node] if memo[node]
    
    memo[node] = graph[node].sum { |neighbor| count_paths(neighbor, graph, memo) }
    memo[node]
  end
end

result1 = ElevenPart1Solver.new(TEST_DATA).solve
puts "Test data result: #{result1} (expected 5)"
puts "Part 1 result: #{ElevenPart1Solver.new.solve}"

class ElevenPart2Solver
  FIRST = 'svr'
  TARGET = 'out'
  REQUIRED_TARGETS = Set['dac', 'fft'].freeze

  def initialize(input = INPUT.dup)
    @input = input.to_h.tap do |h|
      h.default_proc = ->(hash, key) { hash[key] = [] }
    end
  end

  def solve
    count_paths_with_targets(FIRST, REQUIRED_TARGETS.dup, @input)
  end

  def count_paths_with_targets(node, targets_needed, graph, memo = {})
    # Base case: reached 'out'
    if node == TARGET
      return targets_needed.empty? ? 1 : 0
    end
    
    # Check memo - key is (node, set of targets still needed)
    cache_key = [node, targets_needed.sort]
    return memo[cache_key] if memo[cache_key]
    
    # Update which targets we've visited
    remaining = targets_needed.dup
    remaining.delete(node)
    
    # Sum paths from all neighbors
    graph[node].sum do |neighbor|
      count_paths_with_targets(neighbor, remaining, graph, memo)
    end.tap do |total|
      memo[cache_key] = total
    end
  end
end

result2 = ElevenPart2Solver.new(TEST_DATA_PART2).solve
puts "Test data part 2 result: #{result2} (expected 2)"
puts "Part 2 result: #{ElevenPart2Solver.new.solve}"