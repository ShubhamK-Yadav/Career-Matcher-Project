# frozen_string_literal: true

# == Schema Information
#
# Table name: career_hop_distances
#
#  id           :bigint           not null, primary key
#  hop_distance :integer          not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  career_a_id  :bigint           not null
#  career_b_id  :bigint           not null
#
# Indexes
#
#  index_career_hop_distances_on_career_a_id                  (career_a_id)
#  index_career_hop_distances_on_career_a_id_and_career_b_id  (career_a_id,career_b_id) UNIQUE
#  index_career_hop_distances_on_career_b_id                  (career_b_id)
#  index_career_hop_distances_on_career_b_id_and_career_a_id  (career_b_id,career_a_id) UNIQUE
#  index_career_hop_distances_on_hop_distance                 (hop_distance)
#
# Foreign Keys
#
#  fk_rails_...  (career_a_id => careers.id)
#  fk_rails_...  (career_b_id => careers.id)
#
FactoryBot.define do
  factory :career_hop_distance do
    association :career_a, factory: :career
    association :career_b, factory: :career
    hop_distance { 1 }
  end
end
