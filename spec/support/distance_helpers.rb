# frozen_string_literal: true

# spec/support/distance_helpers.rb

module DistanceHelpers
  # Returns a hash of sorted [career_a_id, career_b_id] => hop_distance for all unique pairs in the given careers array
  def hop_distances_for_careers(careers) # rubocop:disable Metrics/MethodLength
    distances = {}
    careers.each do |career_a|
      careers.each do |career_b|
        next if career_a == career_b

        distance = CareerHopDistance.find_by(
          '(career_a_id = ? AND career_b_id = ?) OR (career_a_id = ? AND career_b_id = ?)',
          career_a.id, career_b.id, career_b.id, career_a.id
        )&.hop_distance
        distances[[career_a.id, career_b.id].sort] = distance if distance
      end
    end
    distances
  end
end
