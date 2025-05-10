# frozen_string_literal: true

# == Schema Information
#
# Table name: career_hop_distances
#
#  id               :bigint           not null, primary key
#  career_a_id      :bigint           not null
#  career_b_id      :bigint           not null
#  hop_distance     :integer          not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#
# Indexes
#
#  index_career_hop_distances_on_career_a_id_and_career_b_id  (career_a_id,career_b_id) UNIQUE
#  index_career_hop_distances_on_career_b_id_and_career_a_id  (career_b_id,career_a_id) UNIQUE
#
class CareerHopDistance < ApplicationRecord
  belongs_to :career_a, class_name: 'Career'
  belongs_to :career_b, class_name: 'Career'

  validates :hop_distance, presence: true, numericality: { only_integer: true }
  validates :career_a_id, uniqueness: { scope: :career_b_id }
  validate :career_a_and_b_are_different

  private

  def career_a_and_b_are_different
    return unless career_a_id == career_b_id

    errors.add(:career_b_id, 'must be different from career_a')
  end
end
