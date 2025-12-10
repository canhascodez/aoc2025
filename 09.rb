# frozen_string_literal: true

# Advent of Code 2025 - Day 9

parser = ->(line) { line.split(',').map(&:to_i) }
INPUT = File.readlines('09_input.txt', chomp: true).map(&parser)

TEST_DATA = <<~END_DATA.lines(chomp: true).map(&parser)
7,1
11,1
11,7
9,7
9,5
2,5
2,3
7,3
END_DATA

def area(points)
  xs = points.map(&:first)
  ys = points.map(&:last)
  (1 + xs.max - xs.min) * (1 + ys.max - ys.min)
end

def part1(input = INPUT.dup)
  input.combination(2).max_by do |(point1, point2)|
    area([point1, point2])
  end.then { |points| area(points) }
end

def inside_polygon?(point, edges)
  x, y = point
  
  # Check if point is on any edge (early return if on boundary)
  on_edge = edges.any? do |(x1, y1), (x2, y2)|
    if x1 == x2  # Vertical edge
      x == x1 && y.between?([y1, y2].min, [y1, y2].max)
    elsif y1 == y2  # Horizontal edge
      y == y1 && x.between?([x1, x2].min, [x1, x2].max)
    else
      false
    end
  end
  
  return true if on_edge
  
  # Ray casting algorithm for interior
  edges.count do |(x1, y1), (x2, y2)|
    ((y1 > y) != (y2 > y)) && (x < (x2 - x1) * (y - y1) / (y2 - y1).to_f + x1)
  end.odd?
end

def rectangle_fully_inside?(min_x, max_x, min_y, max_y, edges)
  # Check all 4 corners first (fast rejection)
  corners = [
    [min_x, min_y], [min_x, max_y],
    [max_x, min_y], [max_x, max_y]
  ]
  
  return false unless corners.all? { |pt| inside_polygon?(pt, edges) }
  
  # Sample points on the perimeter (much faster than checking all interior)
  # If all perimeter points are inside, assume interior is too (convex assumption)
  
  # Sample top and bottom edges
  step_x = [(max_x - min_x) / 50, 1].max
  return false unless (min_x..max_x).step(step_x).all? do |x|
    inside_polygon?([x, min_y], edges) && inside_polygon?([x, max_y], edges)
  end
  
  # Sample left and right edges
  step_y = [(max_y - min_y) / 50, 1].max
  (min_y..max_y).step(step_y).all? do |y|
    inside_polygon?([min_x, y], edges) && inside_polygon?([max_x, y], edges)
  end
end

def part2(input = INPUT.dup)
  polygon = input
  red_set = input.to_set
  
  # Pre-compute edges once
  edges = polygon.each_with_index.map { |pt, i| [pt, polygon[(i + 1) % polygon.size]] }
  
  # Memoize inside_polygon? results
  inside_cache = Hash.new { |h, k| h[k] = inside_polygon?(k, edges) }
  
  input.combination(2).reduce(0) do |max_area, ((x1, y1), (x2, y2))|
    min_x, max_x = [x1, x2].minmax
    min_y, max_y = [y1, y2].minmax
    area = (max_x - min_x + 1) * (max_y - min_y + 1)
    
    # Early termination if area can't beat current max
    next max_area if area <= max_area
    
    # Both corners must be red tiles
    next max_area unless red_set.include?([x1, y1]) && red_set.include?([x2, y2])
    
    # Check all 4 corners first
    corners = [
      [min_x, min_y], [min_x, max_y],
      [max_x, min_y], [max_x, max_y]
    ]
    next max_area unless corners.all?(&inside_cache)
    
    # Sample top and bottom edges
    step_x = [(max_x - min_x) / 50, 1].max
    next max_area unless (min_x..max_x).step(step_x).all? do |x|
      inside_cache[[x, min_y]] && inside_cache[[x, max_y]]
    end
    
    # Sample left and right edges
    step_y = [(max_y - min_y) / 50, 1].max
    (min_y..max_y).step(step_y).all? do |y|
      inside_cache[[min_x, y]] && inside_cache[[max_x, y]]
    end ? area : max_area
  end
end

result1 = part1(TEST_DATA)
raise("Part 1 test failed with value: #{result1}") unless result1 == 50

puts "Part 1: #{part1}"

result2 = part2(TEST_DATA)
puts "Part 2 test result: #{result2} (expected 24)"
raise("Part 2 test failed with value: #{result2}") unless result2 == 24

final_result2 = part2(INPUT)
raise("Part 2 test failed with value: #{final_result2}") unless final_result2 == 1501292304

