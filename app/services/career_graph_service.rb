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

    current_career = Career.includes(
      :career_type,
      successors: [],
      career_promotions: [],
      career_qualifications: :qualification,
      career_sfia_skills: :sfia_skill
    ).find(current_career_id)

    all_careers = Career.includes(:career_type).to_a
    all_careers.index_by(&:id)

    # Preload all successors
    promotions = CareerPromotion.where(career_id: all_careers.map(&:id)).pluck(:career_id, :successor_id)
    successor_map = promotions.group_by(&:first).transform_values { |pairs| pairs.map(&:last) }

    # Preload all adjacents  with career_type and matching levels
    adjacents = CareerAdjacency
                .joins('INNER JOIN careers AS src ON src.career_type_id = career_adjacencies.career_type_id')
                .joins('INNER JOIN careers AS dst ON dst.career_type_id = career_adjacencies.adjacent_id')
                .where('src.level = dst.level')
                .pluck('src.id', 'dst.id')
    adjacent_map = adjacents.group_by(&:first).transform_values { |pairs| pairs.map(&:last) }

    included_career_ids = Set.new([current_career.id])
    edges = []
    visited = Set.new([current_career.id])
    queue = [[current_career.id, 0]]

    # Performs BFS through the extraccted maps, creates edge relations for us to use in the graph
    while queue.any?
      career_id, distance = queue.shift
      next if distance >= CareerHopDistanceService::MAX_HOPS

      # Successor edges
      (successor_map[career_id] || []).each do |succ_id|
        edges << { source: career_id, target: succ_id, type: 'successor' }
        next if visited.include?(succ_id)

        visited.add(succ_id)
        included_career_ids << succ_id
        queue << [succ_id, distance + 1]
      end

      # Adjacent edges
      (adjacent_map[career_id] || []).each do |adj_id|
        edges << { source: career_id, target: adj_id, type: 'adjacent' }
        next if visited.include?(adj_id)

        visited.add(adj_id)
        included_career_ids << adj_id
        queue << [adj_id, distance + 1]
      end
    end

    # Preload all hop distances for involved careers in one go
    hop_distances = CareerHopDistance
                    .where(career_a_id: included_career_ids.to_a, career_b_id: included_career_ids.to_a)
                    .pluck(:career_a_id, :career_b_id, :hop_distance)

    hop_distance_map = {}
    hop_distances.each do |a_id, b_id, dist|
      hop_distance_map[[a_id, b_id]] = dist
    end

    # Load all node metadata in one query
    node_careers = Career.includes(
      :career_type,
      career_qualifications: :qualification
      # Generate nodes with hop distances for each career
    ).where(id: included_career_ids.to_a)

    # Creates node from each career that can be used with graph
    nodes = node_careers.map do |career|
      {
        id: career.id,
        name: career.name,
        level: career.level,
        career_type: career.career_type.title,
        salary_lower: career.salary_lower,
        salary_upper: career.salary_upper,
        description: career.description,
        hop_distance: hop_distance_map[[current_career.id, career.id]],
        sfia_skills: career.career_sfia_skills.map do |cs|
          {
            id: cs.sfia_skill.id,
            title: cs.sfia_skill.title,
            level: cs.sfia_level
          }
        end,
        qualifications: career.career_qualifications.map do |cq|
          {
            id: cq.qualification.id,
            title: cq.qualification.title
          }
        end
      }
    end

    { nodes: nodes, edges: edges }
  end

  private

  def generate_full_graph
    # Load all careers with their associations in a single query
    careers = Career.includes(
      career_sfia_skills: :sfia_skill,
      career_qualifications: :qualification,
      career_type: [],
      hop_distances_as_a: [],
      hop_distances_as_b: [],
      successors: [],
      adjacent_careers: []
    ).all

    nodes = careers.map do |career|
      {
        id: career.id,
        name: career.name,
        level: career.level,
        career_type: career.career_type.title,
        salary_lower: career.salary_lower,
        salary_upper: career.salary_upper,
        description: career.description,
        sfia_skills: career.career_sfia_skills.map do |cs|
          {
            id: cs.sfia_skill.id,
            title: cs.sfia_skill.title,
            level: cs.sfia_level
          }
        end,
        qualifications: career.career_qualifications.map do |cq|
          {
            id: cq.qualification.id,
            title: cq.qualification.title
          }
        end
      }
    end

    edges = []
    careers.each do |career|
      # Add successor edges
      career.successors.each do |successor|
        edges << {
          source: career.id,
          target: successor.id,
          type: 'successor'
        }
      end

      # Add adjacent edges only for careers at the same level
      career.similar_level_adjacent_careers.each do |adjacent|
        edges << {
          source: career.id,
          target: adjacent.id,
          type: 'adjacent'
        }
      end
    end

    { nodes: nodes, edges: edges }
  end

  def calculate_hop_distances(nodes, edges)
    # Create a map of node IDs to their indices for faster lookup
    node_index_map = nodes.each_with_index.to_h { |node, i| [node[:id], i] }

    # Create adjacency lists for both all edges and successor-only edges
    adjacency_list = Array.new(nodes.length) { [] }
    successor_adjacency_list = Array.new(nodes.length) { [] }

    edges.each do |edge|
      source_idx = node_index_map[edge[:source]]
      target_idx = node_index_map[edge[:target]]

      # Add to general adjacency list
      adjacency_list[source_idx] << target_idx
      adjacency_list[target_idx] << source_idx

      # Add to successor-only adjacency list if it's a successor edge
      successor_adjacency_list[source_idx] << target_idx if edge[:label] == 'Successor'
    end

    # For each node, calculate its hop distance to all other nodes
    nodes.each_with_index do |node, i|
      # Calculate general distances (capped at 7)
      general_distances = Array.new(nodes.length, Float::INFINITY)
      general_distances[i] = 0

      queue = [i]
      visited = Set.new([i])

      while queue.any?
        current = queue.shift
        adjacency_list[current].each do |neighbour|
          next if visited.include?(neighbour)

          new_distance = general_distances[current] + 1
          next unless new_distance <= 7 # Cap at 7 hops

          general_distances[neighbour] = new_distance
          visited.add(neighbour)
          queue << neighbour
        end
      end

      # Calculate successor-only distances (uncapped)
      successor_distances = Array.new(nodes.length, Float::INFINITY)
      successor_distances[i] = 0

      queue = [i]
      visited = Set.new([i])

      while queue.any?
        current = queue.shift
        successor_adjacency_list[current].each do |neighbor|
          next if visited.include?(neighbor)

          successor_distances[neighbor] = successor_distances[current] + 1
          visited.add(neighbor)
          queue << neighbor
        end
      end

      # Store both distance arrays in the node
      node[:hop_distances] = general_distances
      node[:successor_distances] = successor_distances
    end
  end
end
