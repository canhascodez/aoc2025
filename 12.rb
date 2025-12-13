# frozen_string_literal: true

# Advent of Code 2025 - Day 12

# Parse raw data into structured format
# Returns: { shapes: [Array of shape grids], regions: [Array of region specs] }
parse_data = lambda do |raw_data|
  sections = raw_data.map(&:strip).reject(&:empty?)
  
  regions_text = sections.pop
  regions = regions_text.split("\n").map do |line|
    parts = line.split(": ")
    dims = parts[0].match(/^(\d+)x(\d+)/).captures.map(&:to_i)
    counts = parts[1].split.map(&:to_i)
    { width: dims[0], height: dims[1], counts: counts }
  end
  
  shapes = sections.each_with_object([]) do |section, acc|
    lines = section.split("\n")
    idx = lines[0].match(/^(\d+):/)[1].to_i
    grid = lines[1..].map { |line| line.chars.map { |c| c == '#' } }
    acc[idx] = grid
  end
  
  { shapes: shapes, regions: regions }
end

TEST_DATA = <<~END_DATA.split("\n\n")
  0:
  ###
  ##.
  ##.

  1:
  ###
  ##.
  .##

  2:
  .##
  ###
  ##.

  3:
  ##.
  ###
  ##.

  4:
  ###
  #..
  ###

  5:
  ###
  .#.
  ###

  4x4: 0 0 0 0 2 0
  12x5: 1 0 1 0 2 2
  12x5: 1 0 1 0 3 2
END_DATA

INPUT = File.read('12_input.txt').split("\n\n")

class Day12Part1
  attr_reader :shapes, :regions, :shape_variants

  def initialize(data = INPUT.dup)
    @shapes = data[:shapes]
    @regions = data[:regions]
    @shape_variants = precompute_variants
  end

  def solve
    @regions.count do |region|
      area = region[:width] * region[:height]
      needed_space = region[:counts].each_with_index.sum do |count, idx|
        next 0 if count.zero?
        pair_area_opt = @shape_variants[idx][:tight_pair_area]
        if pair_area_opt.nil?
          count * 9
        else
          pairs = count / 2
          singles = count % 2
          pairs * pair_area_opt + singles * 9
        end
      end
      needed_space <= area
    end
  end

  private

  # Precompute tight pair area for each shape
  def precompute_variants
    @shapes.each_with_index.map do |grid, idx|
      cells = extract_cells(grid)
      tight_pair_area = detect_tight_pair_area(cells)
      [idx, { tight_pair_area: tight_pair_area }]
    end.to_h
  end
  
  # Extract all cells occupied by a shape
  def extract_cells(grid)
    grid.each_with_index.flat_map { |row, r| row.each_with_index.map { |cell, c| [r, c] if cell }.compact }
  end
  
  # Get bounding box dimensions
  def get_bounds(cells)
    return [1, 1] if cells.empty?
    max_r = cells.map(&:first).max
    max_c = cells.map(&:last).max
    [max_c + 1, max_r + 1]
  end
  
  # Detect tight pair area - matches Rust algorithm exactly
  def detect_tight_pair_area(cells)
    tiles = cells.length
    tiles2 = 2 * tiles
    
    # Reference area: minimum of (h * 2w) or (2h * w)
    w, h = get_bounds(cells)
    ref_area = [h * (2 * w), (2 * h) * w].min
    ref_waste = ref_area - tiles2
    
    # Generate all 8 orientations
    orients = generate_all_orientations(cells)
    
    # Try all pairs of orientations and all offsets
    result = (-3..3).flat_map do |dy|
      (-3..3).flat_map do |dx|
        orients.flat_map do |orient_a|
          orients.flat_map do |orient_b|
            cells_a = orient_a[:cells]
            w_a = orient_a[:w]
            h_a = orient_a[:h]
            
            cells_b = orient_b[:cells]
            w_b = orient_b[:w]
            h_b = orient_b[:h]
            
            cells_b_set = Set.new(cells_b)
            
            # Check for overlap
            has_overlap = cells_a.any? do |y, x|
              bx = x - dx
              by = y - dy
              bx >= 0 && by >= 0 && bx < w_b && by < h_b && cells_b_set.include?([by, bx])
            end
            
            next [] if has_overlap
            
            # Calculate bounding box: A at (0,0), B at (dx, dy)
            min_x = [0, dx].min
            min_y = [0, dy].min
            max_x = [w_a, dx + w_b].max
            max_y = [h_a, dy + h_b].max
            
            area = (max_x - min_x) * (max_y - min_y)
            waste = area - tiles2
            
            # Only keep if waste is better than reference
            waste < ref_waste ? [area] : []
          end
        end
      end
    end
    
    result.empty? ? nil : result.min
  end
  
  # Generate all 8 orientations (4 rotations + 4 flipped)
  def generate_all_orientations(cells)
    orients = Set.new
    current = cells
    w, h = get_bounds(current)
    
    4.times do
      # Add current rotation
      norm = normalize_cells(current)
      nw, nh = get_bounds(norm)
      orients.add([norm, nw, nh])
      
      # Add flipped version
      flipped = current.map { |y, x| [y, w - 1 - x] }
      norm_flip = normalize_cells(flipped)
      nw_f, nh_f = get_bounds(norm_flip)
      orients.add([norm_flip, nw_f, nh_f])
      
      # Rotate 90 degrees clockwise
      current = rotate_90(current, w, h)
      w, h = h, w
    end
    
    orients.map { |cells, w, h| { cells: cells, w: w, h: h } }
  end
  
  # Rotate 90 degrees clockwise
  def rotate_90(cells, w, h)
    cells.map { |y, x| [x, h - 1 - y] }
  end
  
  # Normalize cells so minimum is at [0,0]
  def normalize_cells(cells)
    return cells if cells.empty?
    min_r = cells.map(&:first).min
    min_c = cells.map(&:last).min
    cells.map { |r, c| [r - min_r, c - min_c] }.sort
  end
end

# Parse test and input data
test_parsed = parse_data.call(TEST_DATA)
input_parsed = parse_data.call(INPUT)

solver = Day12Part1.new(test_parsed)
puts "Test result: #{solver.solve}"

puts "Part 1 result: #{Day12Part1.new(input_parsed).solve}"