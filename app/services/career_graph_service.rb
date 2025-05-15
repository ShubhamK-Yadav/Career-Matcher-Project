# frozen_string_literal: true

# Career Graph Service to generate the graph for the career graph
class CareerGraphService # rubocop:disable Metrics/ClassLength
  MAX_HOPS = 4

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

  def generate_graph(current_career_id = nil) # rubocop:disable Metrics/MethodLength,Metrics/AbcSize
    return generate_full_graph unless current_career_id

    current_career = find_current_career(current_career_id)
    all_careers = Career.includes(:career_type).to_a
    successor_map = load_successors(all_careers)
    adjacent_map = load_adjacents

    graph_context = {
      current_career_id: current_career.id,
      successor_map: successor_map,
      adjacent_map: adjacent_map,
      included_career_ids: Set.new([current_career.id]),
      edges: [],
      visited: Set.new([current_career.id]),
      queue: [[current_career.id, 0]]
    }

    included_career_ids, edges = build_graph_traversal(graph_context)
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

  def build_graph_traversal(context)
    # Performs BFS through the extracted maps, creates edge relations for us to use in the graph
    while context[:queue].any?
      career_id, distance = context[:queue].shift
      next if distance >= MAX_HOPS

      process_successors(context, career_id, distance)
      process_adjacents(context, career_id, distance)
    end

    [context[:included_career_ids], context[:edges]]
  end

  def process_successors(context, career_id, distance)
    (context[:successor_map][career_id] || []).each do |succ_id|
      context[:edges] << { source: career_id, target: succ_id, type: 'successor' }

      next if context[:visited].include?(succ_id)

      update_traversal_state(context, succ_id, distance)
    end
  end

  def process_adjacents(context, career_id, distance)
    (context[:adjacent_map][career_id] || []).each do |adj_id|
      context[:edges] << { source: career_id, target: adj_id, type: 'adjacent' }

      next if context[:visited].include?(adj_id)

      update_traversal_state(context, adj_id, distance)
    end
  end

  def update_traversal_state(context, target_id, distance)
    context[:visited].add(target_id)
    context[:included_career_ids] << target_id
    context[:queue] << [target_id, distance + 1]
  end

  def load_hop_distances(included_career_ids, _current_career_id)
    hop_distances = CareerHopDistance
                    .where(career_a_id: included_career_ids.to_a, career_b_id: included_career_ids.to_a)
                    .pluck(:career_a_id, :career_b_id, :hop_distance)

    build_hop_distance_map(hop_distances)
  end

  def build_hop_distance_map(hop_distances)
    hop_distance_map = {}
    hop_distances.each do |a_id, b_id, dist|
      hop_distance_map[[a_id, b_id]] = dist
    end
    hop_distance_map
  end

  def build_nodes(included_career_ids, hop_distance_map, current_career_id)
    node_careers = Career.includes(
      :career_type,
      career_sfia_skills: :sfia_skill,
      career_qualifications: :qualification
    ).where(id: included_career_ids.to_a)

    node_careers.map do |career|
      build_node(career, hop_distance_map, current_career_id)
    end
  end

  def build_node(career, hop_distance_map, current_career_id) # rubocop:disable Metrics/MethodLength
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
        level: cs.sfia_level,
        link: cs.sfia_skill.link,
        time_estimation_in_weeks: cs.sfia_skill.time_estimation_in_weeks
      }
    end
  end

  def extract_qualifications(career)
    career.career_qualifications.map do |cq|
      {
        id: cq.qualification.id,
        title: cq.qualification.title,
        prefix: cq.qualification.prefix,
        highly_recommended: cq.highly_recommended,
        education_level: cq.qualification.education_level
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
    build_node_base(career).merge(
      sfia_skills: extract_sfia_skills(career),
      qualifications: extract_qualifications(career)
    )
  end

  def build_node_base(career)
    {
      id: career.id,
      name: career.name,
      level: career.level,
      career_type: career.career_type.title,
      salary_lower: career.salary_lower,
      salary_upper: career.salary_upper,
      description: career.description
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
end
