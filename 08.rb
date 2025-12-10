# frozen_string_literal: true

# Advent of Code 2025 - Day 8

parser = ->(line) { line.split(',').map(&:to_i) }
INPUT = File.readlines('08_input.txt', chomp: true).map(&parser)

TEST_DATA = <<~END_DATA.lines(chomp: true).map(&parser)
162,817,812
57,618,57
906,360,560
592,479,940
352,342,300
466,668,158
542,29,236
431,825,988
739,650,466
52,470,668
216,146,977
819,987,18
117,168,530
805,96,715
346,949,466
970,615,88
941,993,340
862,61,35
984,92,344
425,690,689
END_DATA

def distance(point1, point2)
  x1, y1, z1 = point1
  x2, y2, z2 = point2
  Math.sqrt((x2 - x1)**2 + (y2 - y1)**2 + (z2 - z1)**2)
end

def build_graph(input, pairs)
  graph = Hash.new { |h, k| h[k] = Set.new }
  pairs.each do |point1, point2|
    idx1 = input.index(point1)
    idx2 = input.index(point2)
    graph[idx1] << idx2
    graph[idx2] << idx1
  end
  graph
end

def find_circuits(graph)
  visited = Set.new
  graph.each_key.with_object([]) do |start, circuits|
    next if visited.include?(start)

    circuit = Set.new
    queue = [start]
    while queue.any?
      node = queue.shift
      next if visited.include?(node)

      visited.add(node)
      circuit.add(node)
      graph[node].each { |neighbor| queue << neighbor unless visited.include?(neighbor) }
    end
    circuits << circuit
  end
end

def part1(input = INPUT, neighbors = 1000)
  nearest = input.combination(2).min_by(neighbors) do |point1, point2|
    distance(point1, point2)
  end
  graph = build_graph(input, nearest)
  find_circuits(graph).map(&:size).max(3).reduce(:*)
end

result1 = part1(TEST_DATA, 10)
raise("Part 1 test failed with value: #{result1}") unless result1 == 40

puts "Part 1: #{part1}"

# rubocop:disable Style/ParallelAssignment
def union(parent, node1, node2)
  root1, root2 = find(parent, node1), find(parent, node2)
  parent[root1] = root2 if root1 != root2
end
# rubocop:enable Style/ParallelAssignment

def find(parent, node)
  parent[node] == node ? node : parent[node] = find(parent, parent[node])
end

def part2(input = INPUT.dup)
  pairs = input.combination(2).sort_by { |p1, p2| distance(p1, p2) }
  point_to_idx = input.each_with_index.to_h
  last_connection = nil
  pairs.each_with_object((0...input.size).to_h { |i| [i, i] }) do |(point1, point2), parent|
    idx1 = point_to_idx[point1]
    idx2 = point_to_idx[point2]
    if find(parent, idx1) != find(parent, idx2)
      union(parent, idx1, idx2)
      last_connection = [point1, point2]
    end
  end
  last_connection[0][0] * last_connection[1][0]
end

result2 = part2(TEST_DATA)
raise("Part 2 test failed with value: #{result2}") unless result2 == 25272

puts "Part 2: #{part2}"
