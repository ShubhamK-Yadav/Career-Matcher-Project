# frozen_string_literal: true

# Career Hop Distance Service to calculate the hop distance between careers
class CareerHopDistanceService
  BATCH_SIZE = 200
  MAX_HOPS = 4

  def initialize(max_hops: nil, debug: false)
    @max_hops = max_hops || MAX_HOPS
    @careers = Career.all.includes(:successors, :adjacent_careers)
    @career_map = @careers.index_by(&:id)
    @debug = debug
  end

  # Goes through every single career and calculates the hop distance to every other career
  def recalculate_all
    puts 'WARNING: This operation will calculate hop distances.' if @debug
    puts 'This is optimized for sparse graphs using per-node BFS.' if @debug
    CareerHopDistance.delete_all
    connections = get_all_connections
    calculate_all_distances(connections)
  end

  def recalculate_for_career(career)
    puts "Recalculating distances for #{career.name}" if @debug
    puts "Deleting existing distances for career #{career.id}" if @debug
    connections = get_all_connections
    reverse_connections = get_all_reverse_connections
    CareerHopDistance.where('career_a_id = ? OR career_b_id = ?', career.id, career.id).delete_all

    puts "Starting distance calculations for #{career.name}" if @debug
    calculate_career_distances(career, connections)
    calculate_career_distances(career, reverse_connections, reverse_connections: true)
  end

  def recalculate_for_career_type(career_type)
    puts "Recalculating distances for #{career_type.title}" if @debug
    puts "Deleting existing distances for career type #{career_type.id}" if @debug
    CareerHopDistance.where('career_a_id IN (?) OR career_b_id IN (?)', career_type.careers.pluck(:id),
                            career_type.careers.pluck(:id)).delete_all

    puts "Starting distance calculations for #{career_type.title}" if @debug
    connections = get_all_connections
    career_type.careers.each do |career|
      calculate_career_distances(career, connections)
    end
  end

  private

  def get_all_connections
    all_successor_connections = CareerPromotion.pluck(:career_id,
                                                      :successor_id).group_by(&:first).transform_values do |pairs|
      pairs.map(&:last)
    end

    # Get all career IDs for each career type and its adjacent career types
    all_adjacent_connections = CareerAdjacency
                               .joins(career_type: :careers)
                               .joins('INNER JOIN careers adjacent_careers ON adjacent_careers.career_type_id = career_adjacencies.adjacent_id')
                               .where('careers.level = adjacent_careers.level')
                               .pluck('careers.id', 'adjacent_careers.id')
                               .group_by(&:first)
                               .transform_values do |pairs|
      pairs.map(&:last)
    end

    all_successor_connections.merge(all_adjacent_connections) do |_, successors, adjacents|
      successors + adjacents
    end
  end

  def get_all_reverse_connections
    all_successor_connections = CareerPromotion.pluck(:successor_id,
                                                      :career_id).group_by(&:first).transform_values do |pairs|
      pairs.map(&:last)
    end

    # Get all career IDs for each career type and its adjacent career types
    all_adjacent_connections = CareerAdjacency
                               .joins(adjacent: :careers)
                               .joins('INNER JOIN careers original_careers ON original_careers.career_type_id = career_adjacencies.career_type_id')
                               .where('careers.level = original_careers.level')
                               .pluck('careers.id', 'original_careers.id')
                               .group_by(&:first)
                               .transform_values do |pairs|
      pairs.map(&:last)
    end

    all_successor_connections.merge(all_adjacent_connections) do |_, successors, adjacents|
      successors + adjacents
    end
  end

  def calculate_all_distances(connections)
    total = @careers.count
    puts "Processing #{total} careers..." if @debug

    # Batch processes calculating the distances for careers
    @careers.find_each(batch_size: BATCH_SIZE).with_index do |career, i|
      puts "  #{i + 1}/#{total}: #{career.name}" if @debug
      calculate_career_distances(career, connections)
    end
  end

  def calculate_career_distances(career, connections, reverse_connections: false)
    hop_count = 0
    visited_ids = Set.new([career.id])
    queue = [career]
    distances_to_save = []

    # Preload all existing distance records for this career as source
    existing_distances = CareerHopDistance.where(career_a: career).index_by(&:career_b_id)

    # Has maximum hop iteration of max_hops and continously adds newly processed careers to the queue
    # until all careers are processed or the maximum hops are reached
    while hop_count < @max_hops && queue.any?
      next_queue = []

      queue.each do |current_career|
        next if connections[current_career.id].nil?

        connections[current_career.id].each do |successor_id|
          next if visited_ids.include?(successor_id)

          distance = hop_count + 1
          visited_ids.add(successor_id)

          existing = existing_distances[successor_id]
          # Reverses connections to save the distance in the opposite direction encase of a reverse connection via
          #  the get_all_reverse_connections method
          if existing
            existing.hop_distance = distance
          else
            distances_to_save << if reverse_connections
                                   {
                                     career_a_id: successor_id,
                                     career_b_id: career.id,
                                     hop_distance: distance,
                                     created_at: Time.current,
                                     updated_at: Time.current
                                   }
                                 else
                                   {
                                     career_a_id: career.id,
                                     career_b_id: successor_id,
                                     hop_distance: distance,
                                     created_at: Time.current,
                                     updated_at: Time.current
                                   }
                                 end
          end

          next_queue << @career_map[successor_id]
        end
      end

      queue = next_queue
      hop_count += 1
    end

    # Bulk insert or update
    CareerHopDistance.upsert_all(distances_to_save, unique_by: %i[career_a_id career_b_id]) if distances_to_save.any?
  end

  def save_distance(career_a, career_b, distance) # rubocop:disable Metrics/MethodLength
    puts "    Attempting to save distance: #{career_a.name} -> #{career_b.name} = #{distance}" if @debug

    distance_record = CareerHopDistance.find_by(
      career_a: career_a,
      career_b: career_b
    )

    if distance_record
      puts '      Updating existing distance record' if @debug
      distance_record.update!(hop_distance: distance)
    else
      puts '      Creating new distance record' if @debug
      CareerHopDistance.create!(
        career_a: career_a,
        career_b: career_b,
        hop_distance: distance
      )
    end
  end
end
