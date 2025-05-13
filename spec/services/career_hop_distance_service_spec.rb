# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CareerHopDistanceService do
  let(:career_type) { create(:career_type, title: 'Software Development') }
  let(:career_type2) { create(:career_type, title: 'DevOps') }

  # Create a chain of careers in Software Development
  let(:junior_dev) { create(:career, career_type: career_type, name: 'Junior Developer', level: 1) }
  let(:mid_dev) { create(:career, career_type: career_type, name: 'Mid Developer', level: 2) }
  let(:senior_dev) { create(:career, career_type: career_type, name: 'Senior Developer', level: 3) }

  # Create a chain of careers in DevOps
  let(:junior_devops) { create(:career, career_type: career_type2, name: 'Junior DevOps', level: 1) }
  let(:mid_devops) { create(:career, career_type: career_type2, name: 'Mid DevOps', level: 2) }
  let(:senior_devops) { create(:career, career_type: career_type2, name: 'Senior DevOps', level: 3) }

  before do
    # Set up career promotions
    create(:career_promotion, career: junior_dev, successor: mid_dev)
    create(:career_promotion, career: mid_dev, successor: senior_dev)
    create(:career_promotion, career: junior_devops, successor: mid_devops)
    create(:career_promotion, career: mid_devops, successor: senior_devops)

    # Set up adjacent career types
    create(:career_adjacency, career_type: career_type, adjacent: career_type2)
  end

  describe '#recalculate_all' do
    it 'calculates hop distances for all career pairs' do
      service = described_class.new
      service.recalculate_all

      distances = hop_distances_for_careers([junior_dev, mid_dev, senior_dev, junior_devops, mid_devops, senior_devops])
      expect(distances).to eq({
                                [junior_dev.id, mid_dev.id] => 1,
                                [junior_dev.id, senior_dev.id] => 2,
                                [junior_dev.id, junior_devops.id] => 1,
                                [junior_dev.id, mid_devops.id] => 2,
                                [junior_dev.id, senior_devops.id] => 3,
                                [mid_dev.id, senior_dev.id] => 1,
                                [mid_dev.id, mid_devops.id] => 1,
                                [mid_dev.id, senior_devops.id] => 2,
                                [senior_dev.id, senior_devops.id] => 1,
                                [junior_devops.id, mid_devops.id] => 1,
                                [mid_devops.id, senior_devops.id] => 1,
                                [junior_devops.id, senior_devops.id] => 2
                              })
    end
  end

  describe '#recalculate_for_career' do
    it 'recalculates hop distances for a single career' do
      service = described_class.new

      # First calculate all distances
      service.recalculate_all

      # Delete all hop distances
      CareerHopDistance.delete_all

      # Recalculate for junior_dev
      service.recalculate_for_career(junior_dev)

      # Check that hop distances were recalculated for junior_dev
      expect(CareerHopDistance.where('career_a_id = ? OR career_b_id = ?', junior_dev.id,
                                     junior_dev.id).count).to be > 0

      # Verify specific distances
      expect(CareerHopDistance.find_by(
        '(career_a_id = ? AND career_b_id = ?) OR (career_a_id = ? AND career_b_id = ?)',
        junior_dev.id, mid_dev.id, mid_dev.id, junior_dev.id
      ).hop_distance).to eq(1)
    end
  end

  describe '#recalculate_for_relationships' do
    it 'recalculates hop distances for multiple careers' do
      service = described_class.new

      # First calculate all distances
      service.recalculate_all

      # Delete all hop distances
      CareerHopDistance.delete_all

      # Recalculate for junior_dev and mid_dev
      service.recalculate_for_career(junior_dev)
      service.recalculate_for_career(mid_dev)

      # Check that hop distances were recalculated
      expect(CareerHopDistance.where('career_a_id IN (?) OR career_b_id IN (?)',
                                     [junior_dev.id, mid_dev.id], [junior_dev.id, mid_dev.id]).count).to be > 0

      # Verify specific distances
      expect(CareerHopDistance.find_by(
        '(career_a_id = ? AND career_b_id = ?) OR (career_a_id = ? AND career_b_id = ?)',
        junior_dev.id, mid_dev.id, mid_dev.id, junior_dev.id
      ).hop_distance).to eq(1)
    end
  end

  describe '#recalculate_for_career_type' do
    it 'recalculates hop distances for all careers in a career type' do
      service = described_class.new
      CareerHopDistance.delete_all

      career_type3 = create(:career_type, title: 'Security')

      junior_sec = create(:career, career_type: career_type3, name: 'Junior Sec', level: 1)

      create(:career_adjacency, career_type: career_type3, adjacent: career_type)

      # Recalculate for career_type
      service.recalculate_for_career_type(career_type3)
      # Check that hop distances were recalculated for all careers in career_type
      career_ids = career_type3.careers.pluck(:id)
      expect(CareerHopDistance.where('career_a_id IN (?) OR career_b_id IN (?)', career_ids,
                                     career_ids).count).to be > 0
      # Verify specific distances (e.g., junior_dev to mid_dev)
      expect(CareerHopDistance.find_by(
        '(career_a_id = ? AND career_b_id = ?) OR (career_a_id = ? AND career_b_id = ?)',
        junior_dev.id, junior_sec.id, junior_sec.id, junior_dev.id
      ).hop_distance).to eq(1)
    end
  end

  describe 'hop distance limits' do
    it 'respects MAX_HOPS limit' do
      # Create a long chain of careers
      careers = []
      previous_career = junior_dev

      (1..10).each do |i|
        new_career = create(:career, career_type: career_type, name: "Level #{i} Developer", level: i)
        create(:career_promotion, career: previous_career, successor: new_career)
        careers << new_career
        previous_career = new_career
      end

      service = described_class.new
      service.recalculate_all

      # Check that distances beyond MAX_HOPS are not recorded
      far_career = careers.last
      expect(CareerHopDistance.find_by(
               '(career_a_id = ? AND career_b_id = ?) OR (career_a_id = ? AND career_b_id = ?)',
               junior_dev.id, far_career.id, far_career.id, junior_dev.id
             )).to be_nil
    end
  end
end
