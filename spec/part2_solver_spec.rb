# frozen_string_literal: true

require 'rspec'
require_relative '../10'

describe Part2Solver do
  # Test case 1: From problem description
  let(:test_case_1) do
    [
      [nil, [[3], [1, 3], [2], [2, 3], [0, 2], [0, 1]], [3, 5, 4, 7]]
    ]
  end

  # Test case 2: From problem description
  let(:test_case_2) do
    [
      [nil, [[0, 2, 3, 4], [2, 3], [0, 4], [0, 1, 2], [1, 2, 3, 4]], [7, 5, 12, 7, 2]]
    ]
  end

  # Test case 3: From problem description
  let(:test_case_3) do
    [
      [nil, [[0, 1, 2, 3, 4], [0, 3, 4], [0, 1, 2, 4, 5], [1, 2]], [10, 11, 11, 5, 10, 5]]
    ]
  end

  # Test case from first input line (with known optimal solution)
  let(:test_case_input_line_1) do
    [
      [nil, [[0, 4], [1, 3, 5], [0, 6], [0, 2, 3, 5], [2, 5, 6], [2, 3, 5], [0, 1, 2, 4], [0, 5]], [67, 29, 30, 40, 18, 54, 21]]
    ]
  end

  describe '#solve' do
    it 'returns 10 for test case 1' do
      solver = Part2Solver.new(test_case_1)
      expect(solver.solve).to eq(10)
    end

    it 'returns 12 for test case 2' do
      solver = Part2Solver.new(test_case_2)
      expect(solver.solve).to eq(12)
    end

    it 'returns 11 for test case 3' do
      solver = Part2Solver.new(test_case_3)
      expect(solver.solve).to eq(11)
    end

    it 'returns 92 for input line 1 (known optimal from ILP solver)' do
      solver = Part2Solver.new(test_case_input_line_1)
      expect(solver.solve).to eq(92)
    end
  end 
end
