# frozen_string_literal: true

# Career Graph Service to generate the graph for the career graph
class CareerGraphService
  def initialize(careers)
    @careers = careers.includes(
      career_sfia_skills: :sfia_skill,
      career_qualifications: :qualification,
      successors: [],
      adjacent_careers: [],
      career_type: [],
      hop_distances_as_a: [],
      hop_distances_as_b: []
    )
  end

  def generate_graph(current_career_id = nil)
    return generate_full_graph unless current_career_id

    current_career = find_current_career(current_career_id)
    all_careers = Career.includes(:career_type).to_a
    successor_map = load_successors(all_careers)
    adjacent_map = load_adjacents

    included_career_ids, edges = build_graph_traversal(current_career.id, successor_map, adjacent_map)
    hop_distance_map = load_hop_distances(included_career_ids, current_career.id)
    nodes = build_nodes(included_career_ids, hop_distance_map, current_career.id)

    { nodes: nodes, edges: edges }
  end

  private

  def find_current_career(career_id)
    Career.includes(
      :career_type,
      successors: [],
      career_promotions: [],
      career_qualifications: :qualification,
      career_sfia_skills: :sfia_skill
    ).find(career_id)
  end

  def load_successors(careers)
    promotions = CareerPromotion.where(career_id: careers.map(&:id)).pluck(:career_id, :successor_id)
    promotions.group_by(&:first).transform_values { |pairs| pairs.map(&:last) }
  end

  def load_adjacents
    adjacents = CareerAdjacency
                .joins('INNER JOIN careers AS src ON src.career_type_id = career_adjacencies.career_type_id')
                .joins('INNER JOIN careers AS dst ON dst.career_type_id = career_adjacencies.adjacent_id')
                .where('src.level = dst.level')
                .pluck('src.id', 'dst.id')
    adjacents.group_by(&:first).transform_values { |pairs| pairs.map(&:last) }
  end

  def build_graph_traversal(current_career_id, successor_map, adjacent_map)
    included_career_ids = Set.new([current_career_id])
    edges = []
    visited = Set.new([current_career_id])
    queue = [[current_career_id, 0]]

    # Performs BFS through the extracted maps, creates edge relations for us to use in the graph
    while queue.any?
      career_id, distance = queue.shift
      next if distance >= CareerHopDistanceService::MAX_HOPS

      process_successors(career_id, successor_map, edges, visited, included_career_ids, queue, distance)
      process_adjacents(career_id, adjacent_map, edges, visited, included_career_ids, queue, distance)
    end

    [included_career_ids, edges]
  end

  def process_successors(career_id, successor_map, edges, visited, included_career_ids, queue, distance)
    (successor_map[career_id] || []).each do |succ_id|
      edges << { source: career_id, target: succ_id, type: 'successor' }
      next if visited.include?(succ_id)

      visited.add(succ_id)
      included_career_ids << succ_id
      queue << [succ_id, distance + 1]
    end
  end

  def process_adjacents(career_id, adjacent_map, edges, visited, included_career_ids, queue, distance)
    (adjacent_map[career_id] || []).each do |adj_id|
      edges << { source: career_id, target: adj_id, type: 'adjacent' }
      next if visited.include?(adj_id)

      visited.add(adj_id)
      included_career_ids << adj_id
      queue << [adj_id, distance + 1]
    end
  end

  def load_hop_distances(included_career_ids, _current_career_id)
    hop_distances = CareerHopDistance
                    .where(career_a_id: included_career_ids.to_a, career_b_id: included_career_ids.to_a)
                    .pluck(:career_a_id, :career_b_id, :hop_distance)

    hop_distance_map = {}
    hop_distances.each do |a_id, b_id, dist|
      hop_distance_map[[a_id, b_id]] = dist
    end
    hop_distance_map
  end

  def build_nodes(included_career_ids, hop_distance_map, current_career_id)
    node_careers = Career.includes(
      :career_type,
      career_qualifications: :qualification
    ).where(id: included_career_ids.to_a)

    node_careers.map do |career|
      build_node(career, hop_distance_map, current_career_id)
    end
  end

  def build_node(career, hop_distance_map, current_career_id)
    {
      id: career.id,
      name: career.name,
      level: career.level,
      career_type: career.career_type.title,
      salary_lower: career.salary_lower,
      salary_upper: career.salary_upper,
      description: career.description,
      hop_distance: hop_distance_map[[current_career_id, career.id]],
      sfia_skills: extract_sfia_skills(career),
      qualifications: extract_qualifications(career)
    }
  end

  def extract_sfia_skills(career)
    career.career_sfia_skills.map do |cs|
      {
        id: cs.sfia_skill.id,
        title: cs.sfia_skill.title,
        level: cs.sfia_level
      }
    end
  end

  def extract_qualifications(career)
    career.career_qualifications.map do |cq|
      {
        id: cq.qualification.id,
        title: cq.qualification.title
      }
    end
  end

  def generate_full_graph
    # Load all careers with their associations in a single query
    careers = load_all_careers
    nodes = careers.map { |career| build_full_graph_node(career) }
    edges = build_full_graph_edges(careers)

    { nodes: nodes, edges: edges }
  end

  def load_all_careers
    Career.includes(
      career_sfia_skills: :sfia_skill,
      career_qualifications: :qualification,
      career_type: [],
      hop_distances_as_a: [],
      hop_distances_as_b: [],
      successors: [],
      adjacent_careers: []
    ).all
  end

  def build_full_graph_node(career)
    {
      id: career.id,
      name: career.name,
      level: career.level,
      career_type: career.career_type.title,
      salary_lower: career.salary_lower,
      salary_upper: career.salary_upper,
      description: career.description,
      sfia_skills: extract_sfia_skills(career),
      qualifications: extract_qualifications(career)
    }
  end

  def build_full_graph_edges(careers)
    edges = []

    careers.each do |career|
      # Add successor edges
      add_successor_edges(career, edges)
      # Add adjacent edges only for careers at the same level
      add_adjacent_edges(career, edges)
    end

    edges
  end

  def add_successor_edges(career, edges)
    career.successors.each do |successor|
      edges << {
        source: career.id,
        target: successor.id,
        type: 'successor'
      }
    end
  end

  def add_adjacent_edges(career, edges)
    career.similar_level_adjacent_careers.each do |adjacent|
      edges << {
        source: career.id,
        target: adjacent.id,
        type: 'adjacent'
      }
    end
  end

  def calculate_hop_distances(nodes, edges)
    node_index_map = create_node_index_map(nodes)
    adjacency_list, successor_adjacency_list = create_adjacency_lists(nodes, edges, node_index_map)

    nodes.each_with_index do |node, i|
      calculate_distances_for_node(node, i, adjacency_list, successor_adjacency_list, nodes.length)
    end
  end

  def create_node_index_map(nodes)
    nodes.each_with_index.to_h { |node, i| [node[:id], i] }
  end

  def create_adjacency_lists(nodes, edges, node_index_map)
    adjacency_list = Array.new(nodes.length) { [] }
    successor_adjacency_list = Array.new(nodes.length) { [] }

    edges.each do |edge|
      process_edge_for_adjacency_lists(edge, node_index_map, adjacency_list, successor_adjacency_list)
    end

    [adjacency_list, successor_adjacency_list]
  end

  def process_edge_for_adjacency_lists(edge, node_index_map, adjacency_list, successor_adjacency_list)
    source_idx = node_index_map[edge[:source]]
    target_idx = node_index_map[edge[:target]]

    # Add to general adjacency list
    adjacency_list[source_idx] << target_idx
    adjacency_list[target_idx] << source_idx

    # Add to successor-only adjacency list if it's a successor edge
    successor_adjacency_list[source_idx] << target_idx if edge[:label] == 'Successor'
  end

  def calculate_distances_for_node(node, start_idx, adjacency_list, successor_adjacency_list, node_count)
    # Calculate general distances (capped at 7)
    general_distances = calculate_general_distances(start_idx, adjacency_list, node_count)

    # Calculate successor-only distances (uncapped)
    successor_distances = calculate_successor_distances(start_idx, successor_adjacency_list, node_count)

    # Store both distance arrays in the node
    node[:hop_distances] = general_distances
    node[:successor_distances] = successor_distances
  end

  def calculate_general_distances(start_idx, adjacency_list, node_count)
    distances = Array.new(node_count, Float::INFINITY)
    distances[start_idx] = 0

    queue = [start_idx]
    visited = Set.new([start_idx])

    while queue.any?
      current = queue.shift
      adjacency_list[current].each do |neighbour|
        next if visited.include?(neighbour)

        new_distance = distances[current] + 1
        next unless new_distance <= 7 # Cap at 7 hops

        distances[neighbour] = new_distance
        visited.add(neighbour)
        queue << neighbour
      end
    end

    distances
  end

  def calculate_successor_distances(start_idx, successor_adjacency_list, node_count)
    distances = Array.new(node_count, Float::INFINITY)
    distances[start_idx] = 0

    queue = [start_idx]
    visited = Set.new([start_idx])

    while queue.any?
      current = queue.shift
      successor_adjacency_list[current].each do |neighbor|
        next if visited.include?(neighbor)

        distances[neighbor] = distances[current] + 1
        visited.add(neighbor)
        queue << neighbor
      end
    end

    distances
  end
end
