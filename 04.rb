# frozen_string_literal: true

# Advent of Code 2025 - Day 4

INPUT = File.readlines('04_input.txt', chomp: true).map(&:chars)

class Board
  # rubocop:disable Layout/ExtraSpacing
  NEIGHBORS_OFFSETS = [
    [-1, -1], [0, -1], [1, -1],
    [-1, 0],          [1, 0],
    [-1, 1],  [0, 1],  [1, 1]
  ].freeze
  # rubocop:enable Layout/ExtraSpacing

  def initialize(input)
    @board = input
    @max_x = input.first.length
    @max_y = input.length
  end

  def [](x, y)
    @board[y][x]
  end

  def []=(x, y, value)
    @board[y][x] = value
  end

  def each_neighborhood
    return enum_for(:each_neighborhood) unless block_given?
    (0...@max_x).each do |x|
      (0...@max_y).each do |y|
        yield(neighbors(x, y).map do |nx, ny|
          next if nx.negative? || ny.negative? || nx >= @max_x || ny >= @max_y

          [nx, ny]
        end.compact, [x, y])
      end
    end
  end

  def neighbors(x, y)
    NEIGHBORS_OFFSETS.map { |dx, dy| [x + dx, y + dy] }
  end

  def total_rolls
    @board.sum do |row|
      row.count { |cell| cell == '@' }
    end
  end
end

def part1(input = INPUT)
  board = Board.new(input)
  board.each_neighborhood.count do |neighbors, point|
    neighbors.count { |nx, ny| board[nx, ny] == '@' } < 4 && board[point[0], point[1]] == '@'
  end
end

puts "Part 1: #{part1}"

def part2(input = INPUT)
  board = Board.new(input)
  original_count = board.total_rolls
  marked = true
  while marked
    board, marked = mark_board(board)
    board = remove_marked(board)
  end
  original_count - board.total_rolls
end

def mark_board(board)
  marked = false
  board.each_neighborhood do |neighbors, (x, y)|
    neighbor_count = neighbors.count { |nx, ny| %w[@ m].include?(board[nx, ny]) }
    if neighbor_count < 4 && board[x, y] == '@'
      board[x, y] = 'm'
      marked = true
    end
  end
  [board, marked]
end

def remove_marked(board)
  board.each_neighborhood do |_, (x, y)|
    board[x, y] = '.' if board[x, y] == 'm'
  end
  board
end

TEST_INPUT = <<~END_DATA
  ..@@.@@@@.
  @@@.@.@.@@
  @@@@@.@.@@
  @.@@@@..@.
  @@.@@@@.@@
  .@@@@@@@.@
  .@.@.@.@@@
  @.@@@.@@@@
  .@@@@@@@@.
  @.@.@@@.@.
END_DATA

test_value = part2(TEST_INPUT.lines.map { |line| line.chomp.chars })
raise("Part 2 test failed with value: #{test_value}") unless test_value == 43

puts "Part 2: #{part2}"
