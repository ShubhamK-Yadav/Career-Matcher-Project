# frozen_string_literal: true

# Service to calculate distances between nodes in a graph
class GraphDistanceCalculatorService
  MAX_HOPS = 7

  def initialize(nodes, edges)
    @nodes = nodes
    @edges = edges
    @node_index_map = create_node_index_map
    @adjacency_list, @successor_adjacency_list = create_adjacency_lists
  end

  def calculate_distances
    @nodes.each_with_index do |node, i|
      calculate_distances_for_node(node, i)
    end
    @nodes
  end

  private

  def calculate_distances_for_node(node, start_idx)
    # Calculate general distances (capped at MAX_HOPS)
    general_distances = calculate_general_distances(start_idx)

    # Calculate successor-only distances (uncapped)
    successor_distances = calculate_successor_distances(start_idx)

    # Store both distance arrays in the node
    node[:hop_distances] = general_distances
    node[:successor_distances] = successor_distances
  end

  def create_node_index_map
    @nodes.each_with_index.to_h { |node, i| [node[:id], i] }
  end

  def create_adjacency_lists
    adjacency_list = Array.new(@nodes.length) { [] }
    successor_adjacency_list = Array.new(@nodes.length) { [] }

    @edges.each do |edge|
      process_edge_for_adjacency_lists(edge, adjacency_list, successor_adjacency_list)
    end

    [adjacency_list, successor_adjacency_list]
  end

  def process_edge_for_adjacency_lists(edge, adjacency_list, successor_adjacency_list)
    source_idx = @node_index_map[edge[:source]]
    target_idx = @node_index_map[edge[:target]]

    # Add to general adjacency list
    adjacency_list[source_idx] << target_idx
    adjacency_list[target_idx] << source_idx

    # Add to successor-only adjacency list if it's a successor edge
    successor_adjacency_list[source_idx] << target_idx if edge[:label] == 'Successor'
  end

  def calculate_general_distances(start_idx)
    distances = initialize_distances(start_idx)
    queue = [start_idx]
    visited = Set.new([start_idx])

    calculate_distances_bfs(queue, visited, @adjacency_list, distances, max_distance: MAX_HOPS)
    distances
  end

  def calculate_successor_distances(start_idx)
    distances = initialize_distances(start_idx)
    queue = [start_idx]
    visited = Set.new([start_idx])

    calculate_distances_bfs(queue, visited, @successor_adjacency_list, distances)
    distances
  end

  def initialize_distances(start_idx)
    distances = Array.new(@nodes.length, Float::INFINITY)
    distances[start_idx] = 0
    distances
  end

  def calculate_distances_bfs(queue, visited, adjacency_list, distances, max_distance: nil) # rubocop:disable Metrics/MethodLength
    while queue.any?
      current = queue.shift

      adjacency_list[current].each do |neighbor|
        next if visited.include?(neighbor)

        new_distance = distances[current] + 1
        next if max_distance && new_distance > max_distance

        distances[neighbor] = new_distance
        visited.add(neighbor)
        queue << neighbor
      end
    end
  end
end
