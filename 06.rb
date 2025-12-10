# frozen_string_literal: true

# Advent of Code 2025 - Day 6

INPUT = File.readlines('06_input.txt')

def part1(input = INPUT)
  input.map { _1.scan(/\S+/) }
       .transpose
       .map(&:reverse)
       .sum { |(op, *ns)| ns.map(&:to_i).reduce(op.to_sym) }
end

puts "Part 1: #{part1}"

def part2(input = INPUT.dup)
  columns = Enumerator.new do |yielder|
    pos = 0
    while pos < input[-1].size
      c = (pos...input[0].size).find { |idx| input.map { _1[idx] }.all?(/\s/) }
      yielder << input.map { _1[pos...c] }
      pos = c + 1
    end
  end
  columns.sum do |(*arrs, op)|
    arrs.map(&:chars).transpose.map { _1.join.to_i }.reduce(op[0].to_sym)
  end
end

puts "Part 2: #{part2}"

TEST_INPUT = <<~END_DATA.lines
  123 328  51 64 
   45 64  387 23 
    6 98  215 314
  *   +   *   +  
END_DATA
result2 = part2(TEST_INPUT)
raise("Part 2 test failed with value: #{result2}") unless result2 == 3263827
