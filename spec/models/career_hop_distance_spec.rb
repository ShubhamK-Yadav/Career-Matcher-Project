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
require 'rails_helper'

RSpec.describe CareerHopDistance, type: :model do
  let(:career_type) { create(:career_type) }
  let(:career_a) { create(:career, career_type: career_type, name: 'Software Engineer', level: 1) }
  let(:career_b) { create(:career, career_type: career_type, name: 'Senior Software Engineer', level: 2) }
  let(:career_c) { create(:career, career_type: career_type, name: 'Lead Software Engineer', level: 3) }
  let(:distance_service) { CareerHopDistanceService.new }

  describe 'validations' do
    it 'is valid with valid attributes' do
      hop_distance = build(:career_hop_distance, career_a: career_a, career_b: career_b, hop_distance: 1)
      expect(hop_distance).to be_valid
    end

    it 'is not valid without a hop_distance' do
      hop_distance = build(:career_hop_distance, career_a: career_a, career_b: career_b, hop_distance: nil)
      expect(hop_distance).not_to be_valid
      expect(hop_distance.errors[:hop_distance]).to include("can't be blank")
    end

    it 'is not valid with a non-integer hop_distance' do
      hop_distance = build(:career_hop_distance, career_a: career_a, career_b: career_b, hop_distance: 1.5)
      expect(hop_distance).not_to be_valid
      expect(hop_distance.errors[:hop_distance]).to include('must be an integer')
    end

    it 'is not valid with the same career for both career_a and career_b' do
      hop_distance = build(:career_hop_distance, career_a: career_a, career_b: career_a, hop_distance: 1)
      expect(hop_distance).not_to be_valid
      expect(hop_distance.errors[:career_b_id]).to include('must be different from career_a')
    end

    it 'enforces uniqueness of career_a_id and career_b_id combination' do
      create(:career_hop_distance, career_a: career_a, career_b: career_b, hop_distance: 1)
      duplicate = build(:career_hop_distance, career_a: career_a, career_b: career_b, hop_distance: 2)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:career_a_id]).to include('has already been taken')
    end
  end

  describe 'associations' do
    it 'belongs to career_a' do
      hop_distance = create(:career_hop_distance, career_a: career_a, career_b: career_b)
      expect(hop_distance.career_a).to eq(career_a)
    end

    it 'belongs to career_b' do
      hop_distance = create(:career_hop_distance, career_a: career_a, career_b: career_b)
      expect(hop_distance.career_b).to eq(career_b)
    end
  end

  describe 'scopes and class methods' do
    before do
      # Create a chain of careers: A -> B -> C
      create(:career_promotion, career: career_a, successor: career_b)
      create(:career_promotion, career: career_b, successor: career_c)

      # Create hop distances
      create(:career_hop_distance, career_a: career_a, career_b: career_b, hop_distance: 1)
      create(:career_hop_distance, career_a: career_a, career_b: career_c, hop_distance: 2)
      create(:career_hop_distance, career_a: career_b, career_b: career_c, hop_distance: 1)
    end

    it 'finds hop distances between two careers' do
      hop_distance = CareerHopDistance.find_by(
        '(career_a_id = ? AND career_b_id = ?) OR (career_a_id = ? AND career_b_id = ?)',
        career_a.id, career_b.id, career_b.id, career_a.id
      )
      expect(hop_distance).to be_present
      expect(hop_distance.hop_distance).to eq(1)
    end
  end

  describe 'integration with CareerHopDistanceUpdateJob' do
    it 'updates hop distances when careers are connected' do
      # Create a promotion relationship
      create(:career_promotion, career: career_a, successor: career_b)

      # Run the job and wait for it to finish
      distance_service.recalculate_for_career(career_a)

      # Check if hop distance was created
      hop_distance = CareerHopDistance.find_by(
        '(career_a_id = ? AND career_b_id = ?) OR (career_a_id = ? AND career_b_id = ?)',
        career_a.id, career_b.id, career_b.id, career_a.id
      )

      expect(hop_distance).to be_present
      expect(hop_distance.hop_distance).to eq(1)
    end

    it 'updates hop distances when careers are adjacent' do
      # Get current distances form
      initial_distances = hop_distances_for_careers([career_a, career_b])

      expect(initial_distances).to eq({})
      create(:career_adjacency, career_type: career_a.career_type, adjacent: career_b.career_type)

      # Run the job
      distance_service.recalculate_for_career(career_a)

      hop_distances_for_careers([career_a, career_b])
    end
  end
end
