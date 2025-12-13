# frozen_string_literal: true

# Advent of Code 2025 - Day 10

INDICATORS = /\[([#.]+)\]/.freeze
WIRING = /\(([0-9,]+)\)/.freeze
JOLTAGE = /\{([0-9,]+)\}/.freeze
PARSER = lambda do |line|
  indicators = line.match(INDICATORS)[1].chars.map { _1 == '#' ? 1 : 0 }
  wiring = line.scan(WIRING).map { _1[0].split(',').map(&:to_i) }
  joltage = line.match(JOLTAGE)[1].split(',').map(&:to_i)
  [indicators, wiring, joltage]
end
INPUT = File.readlines('10_input.txt', chomp: true).lazy.map(&PARSER)

TEST_DATA = <<~END_DATA.lines(chomp: true).map(&PARSER)
  [.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}
  [...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}
  [.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}
END_DATA

# Part 2 Solver using recursive parity-based approach
class Part2Solver
  def initialize(input = INPUT.dup)
    @input = input
    @cache = {}
    @subset_cache = {}
  end

  def solve
    @input.sum do |_indicators, buttons, joltage|
      @cache.clear
      @subset_cache.clear
      solve_recursive(joltage, buttons)
    end
  end

  private

  def solve_recursive(targets, buttons)
    # Base case: all targets are 0
    return 0 if targets.all?(0)

    # Return infinity if any target is negative
    return 1_000_000 if targets.any? { |t| t < 0 }

    # Check cache
    cache_key = targets.dup
    return @cache[cache_key] if @cache[cache_key]

    # Find all valid button subsets that reach the target parities
    target_parities = targets.map { |t| t % 2 }
    valid_subsets = find_valid_subsets(target_parities, buttons)

    # Try each valid subset and recurse with halved targets
    min_presses = 1_000_000

    valid_subsets.each do |subset|
      # Calculate remaining targets after pressing these buttons
      remaining = targets.dup
      subset.each { |button_idx| remaining = apply_button(remaining, buttons[button_idx]) }

      # Check if all remaining targets are even
      next unless remaining.all? { |t| t.even? }

      # Halve all remaining targets and recurse
      halved = remaining.map { |t| t / 2 }
      presses_for_subset = subset.size + 2 * solve_recursive(halved, buttons)
      min_presses = [min_presses, presses_for_subset].min
    end

    @cache[cache_key] = min_presses
    min_presses
  end

  def find_valid_subsets(target_parities, buttons)
    # Cache subsets by buttons configuration so we only compute once per machine
    buttons_key = buttons.hash
    
    unless @subset_cache[buttons_key]
      # Precompute parity results for all possible subsets
      subset_by_parity = {}
      (0...(2 ** buttons.size)).each do |mask|
        result_parities = Array.new(target_parities.size, 0)
        subset_indices = []
        
        (0...buttons.size).each do |i|
          if (mask & (1 << i)).nonzero?
            subset_indices << i
            buttons[i].each { |counter_idx| result_parities[counter_idx] ^= 1 }
          end
        end
        
        parity_key = result_parities
        subset_by_parity[parity_key] ||= []
        subset_by_parity[parity_key] << subset_indices
      end
      
      @subset_cache[buttons_key] = subset_by_parity
    end
    
    # Look up subsets that match target parities
    @subset_cache[buttons_key][target_parities] || []
  end

  def apply_button(targets, button_counters)
    result = targets.dup
    button_counters.each { |counter_idx| result[counter_idx] -= 1 }
    result
  end
end

def part1(input = INPUT)
  input.sum do |indicators, buttons, _joltage|
    solve_row(indicators, buttons)
  end
end

def solve_row(indicators, buttons)
  m = indicators.size
  n = buttons.size

  # Build A (m x n) over GF(2)
  a = Array.new(m) { |i| Array.new(n) { |j| buttons[j].include?(i) ? 1 : 0 } }
  b = indicators.dup

  # Gaussian elimination mod 2 on [A|b]
  row = 0
  pivots = Array.new(n, -1)
  (0...n).each do |col|
    # find a row with a 1 in this column at or below current row
    pivot_row = (row...m).find { |r| a[r][col] == 1 }
    next unless pivot_row

    # swap current row with pivot_row
    if pivot_row != row
      a[row], a[pivot_row] = a[pivot_row], a[row]
      b[row], b[pivot_row] = b[pivot_row], b[row]
    end

    pivots[col] = row

    # eliminate other rows (make column zero except pivot row)
    (0...m).each do |r|
      next if r == row || a[r][col] == 0
      (col...n).each { |c| a[r][c] ^= a[row][c] }
      b[r] ^= b[row]
    end

    row += 1
    break if row == m
  end

  # Check for inconsistency: 0 = 1
  (0...m).each { |r| raise "No solution for row" if a[r].all? { _1 == 0 } && b[r] == 1 }

  # Back substitution to get one solution with free vars = 0
  x = Array.new(n, 0)
  # process columns from right to left
  (n - 1).downto(0) do |col|
    pr = pivots[col]
    next if pr == -1 # free variable, keep 0
    sum = (col + 1...n).reduce(0) { |acc, k| acc ^ (a[pr][k] & x[k]) }
    x[col] = b[pr] ^ sum
  end

  # Build nullspace basis vectors for free variables
  basis = (0...n).filter_map do |f|
    next unless pivots[f] == -1
    v = Array.new(n, 0)
    v[f] = 1
    (0...n).each do |col|
      pr = pivots[col]
      next if pr == -1
      v[col] = a[pr][f]
    end
    v
  end

  # Exact minimization over nullspace combinations when small
  k = basis.size
  if k > 0 && k <= 20
    best = x
    best_cost = x.count(1)
    # iterate all combinations of basis vectors
    (0...(1 << k)).each do |mask|
      next if best_cost == 0
      # start from particular solution x, then apply subset of basis vectors
      candidate = x.dup
      i = 0
      while i < k
        if (mask & (1 << i)) != 0
          v = basis[i]
          candidate = candidate.zip(v).map { |xi, vi| xi ^ vi }
        end
        i += 1
      end
      cost = candidate.count(1)
      if cost < best_cost
        best = candidate
        best_cost = cost
      end
    end
    x = best
  else
    # Fallback greedy minimization when basis too large
    basis.each do |v|
      candidate = x.zip(v).map { |xi, vi| xi ^ vi }
      x = candidate if candidate.count(1) < x.count(1)
    end
  end

  # presses for this machine = number of 1s in minimized x
  x.count(1)
end

def part2(input = INPUT)
  input.map do |_indicators, buttons, joltage|
    result = solve_row_part2(joltage, buttons)
    puts "Buttons: #{buttons.inspect}, Targets: #{joltage.inspect}, Result: #{result}" if input == TEST_DATA
    result
  end.sum
end

def solve_row_part2(targets, buttons)
  # Use the ILP solver via Part2Solver
  solver = Part2Solver.new([[nil, buttons, targets]])
  solver.solve
end

result1 = part1(TEST_DATA)
raise("Part 1 test failed with value: #{result1}") unless result1 == 7

puts "=== Part 2 Test Cases ==="
$DEBUG = true
result2 = part2(TEST_DATA)
$DEBUG = false
puts "Total: #{result2}"
raise("Part 2 test failed with value: #{result2}") unless result2 == 33

puts "Part 1: #{part1}"
puts "Part 2: #{part2}"
