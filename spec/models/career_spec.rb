# frozen_string_literal: true

# == Schema Information
#
# Table name: careers
#
#  id             :bigint           not null, primary key
#  description    :text
#  job_count      :integer
#  level          :integer
#  name           :string
#  salary_lower   :integer
#  salary_upper   :integer
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  career_type_id :bigint           not null
#
# Indexes
#
#  index_careers_on_career_type_id  (career_type_id)
#  index_careers_on_level           (level)
#
# Foreign Keys
#
#  fk_rails_...  (career_type_id => career_types.id)
#
require 'rails_helper'

RSpec.describe Career, type: :model do
  let(:career_type) { create(:career_type) }
  let(:career) { build(:career, career_type: career_type, name: 'Software Engineer', level: 1) }
  let(:career_distance_service) { CareerHopDistanceService.new(debug: false) }
  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(career).to be_valid
    end

    it 'is not valid without a name' do
      career.name = nil
      expect(career).not_to be_valid
      expect(career.errors[:name]).to include("can't be blank")
    end

    it 'is not valid without a career_type' do
      career.career_type = nil
      expect(career).not_to be_valid
      expect(career.errors[:career_type]).to include('must exist')
    end

    it 'is not valid without a level' do
      career.level = nil
      expect(career).not_to be_valid
      expect(career.errors[:level]).to include("can't be blank")
    end

    it 'is not valid with a negative level' do
      career.level = -1
      expect(career).not_to be_valid
      expect(career.errors[:level]).to include('must be greater than or equal to 0')
    end

    it 'validates salary_lower is less than salary_upper' do
      career.salary_lower = 100_000
      career.salary_upper = 50_000
      expect(career).not_to be_valid
      expect(career.errors[:salary_upper]).to include('must be greater than or equal to the lower salary bound')
    end

    it 'allows salary_lower to be equal to salary_upper' do
      career.salary_lower = 50_000
      career.salary_upper = 50_000
      expect(career).to be_valid
    end
  end

  describe 'associations' do
    it 'belongs to a career_type' do
      expect(career.career_type).to eq(career_type)
    end

    it 'has many career_sfia_skills' do
      expect(career).to respond_to(:career_sfia_skills)
    end

    it 'has many sfia_skills through career_sfia_skills' do
      expect(career).to respond_to(:sfia_skills)
    end

    it 'has many career_qualifications' do
      expect(career).to respond_to(:career_qualifications)
    end

    it 'has many qualifications through career_qualifications' do
      expect(career).to respond_to(:qualifications)
    end

    it 'has many career_promotions' do
      expect(career).to respond_to(:career_promotions)
    end

    it 'has many successors through career_promotions' do
      expect(career).to respond_to(:successors)
    end

    it 'has many bookmarks' do
      expect(career).to respond_to(:bookmarks)
    end

    it 'has many users through bookmarks' do
      expect(career).to respond_to(:users)
    end
  end

  describe 'scopes' do
    before do
      @base_career = create(:career, career_type: career_type, name: 'Junior Engineer', level: 1)
      @mid_level_career = create(:mid_level_career, career_type: career_type, name: 'Mid Engineer', level: 2)
      @senior_career = create(:senior_career, career_type: career_type, name: 'Senior Engineer', level: 3)
    end

    it 'orders by level' do
      expect(Career.order_by_level.pluck(:id)).to eq([@base_career.id, @mid_level_career.id, @senior_career.id])
    end

    it 'filters by level' do
      expect(Career.with_level(1).map(&:id)).to include(@base_career.id)
      expect(Career.with_level(1).map(&:id)).not_to include(@mid_level_career.id, @senior_career.id)
    end
  end

  describe 'salary range' do
    before do
      career.salary_lower = 50_000
      career.salary_upper = 80_000
    end

    it 'returns the correct salary range' do
      expect(career.salary_range).to eq('£50,000 - £80,000')
    end

    it 'handles nil salary values' do
      career.salary_lower = nil
      career.salary_upper = nil
      expect(career.salary_range).to eq('Not specified')
    end

    it 'formats large numbers correctly' do
      career.salary_lower = 100_000
      career.salary_upper = 150_000
      expect(career.salary_range).to eq('£100,000 - £150,000')
    end
  end

  describe 'career progression' do
    let(:next_level_career) { create(:career, level: career.level + 1) }

    before do
      create(:career_promotion, career: career, successor: next_level_career)
    end

    it 'returns the next career level' do
      expect(career.next_level_careers).to include(next_level_career)
    end

    it 'returns empty for highest level career' do
      expect(next_level_career.next_level_careers).to be_empty
    end
  end

  describe 'dependent destroy' do
    let!(:saved_career) { create(:career) }
    let!(:qualification) { create(:qualification) }
    let!(:career_qualification) { create(:career_qualification, career: saved_career, qualification: qualification) }
    let!(:sfia_skill) { create(:sfia_skill) }
    let!(:career_sfia_skill) { create(:career_sfia_skill, career: saved_career, sfia_skill: sfia_skill) }

    it 'destroys associated career_qualifications' do
      expect { saved_career.destroy }.to change(CareerQualification, :count).by(-1)
    end

    it 'destroys associated career_sfia_skills' do
      expect { saved_career.destroy }.to change(CareerSfiaSkill, :count).by(-1)
    end

    it 'destroys associated career_promotions' do
      successor = create(:mid_level_devops)
      create(:career_promotion, career: saved_career, successor: successor)
      expect { saved_career.destroy }.to change(CareerPromotion, :count).by(-1)
    end

    it 'destroys associated bookmarks' do
      user = create(:user)
      create(:bookmark, career: saved_career, user: user)
      expect { saved_career.destroy }.to change(Bookmark, :count).by(-1)
    end
  end

  describe 'graph updates with 2n affectiveness' do
    let(:career_type) { create(:career_type, title: 'Software Development') }
    let(:career_type2) { create(:career_type, title: 'DevOps') }

    let(:junior_dev) { create(:career, career_type: career_type, name: 'Junior Developer', level: 1) }
    let(:mid_dev) { create(:career, career_type: career_type, name: 'Mid Developer', level: 2) }
    let(:senior_dev) { create(:career, career_type: career_type, name: 'Senior Developer', level: 3) }

    let(:junior_devops) { create(:career, career_type: career_type2, name: 'Junior DevOps', level: 1) }
    let(:mid_devops) { create(:career, career_type: career_type2, name: 'Mid DevOps', level: 2) }

    before do
      # Initial setup with some existing relationships
      create(:career_promotion, career: junior_dev, successor: mid_dev)
      create(:career_promotion, career: mid_dev, successor: senior_dev)
      create(:career_promotion, career: junior_devops, successor: mid_devops)
      create(:career_adjacency, career_type: career_type, adjacent: career_type2)

      # Calculate initial hop distances
      career_distance_service.recalculate_all
    end

    it 'updates only forward and backward relationships when adding a successor' do
      # Check initial hop distances
      initial_distances = hop_distances_for_careers([junior_dev, mid_dev, senior_dev])

      # Checks the forward backward relationship values for the junior dev career
      expect(initial_distances).to eq({
                                        [junior_dev.id, mid_dev.id].sort => 1,
                                        [mid_dev.id, senior_dev.id].sort => 1,
                                        [junior_dev.id, senior_dev.id].sort => 2
                                      })

      # Create a new career and add it as a successor
      new_senior_dev = create(:career, career_type: career_type, name: 'New Senior Developer', level: 3)
      create(:career_promotion, career: senior_dev, successor: new_senior_dev)

      career_distance_service.recalculate_for_career(new_senior_dev)

      # As we are updating senior_dev to new_senior_dev

      # Check updated hop distances
      updated_distances = hop_distances_for_careers([junior_dev, mid_dev, senior_dev, new_senior_dev])

      # Verify only forward and backward relationships are updated
      expect(updated_distances).to eq({
                                        [junior_dev.id, mid_dev.id].sort => 1,
                                        [mid_dev.id, senior_dev.id].sort => 1,
                                        [senior_dev.id, new_senior_dev.id].sort => 1,
                                        [junior_dev.id, senior_dev.id].sort => 2,
                                        [mid_dev.id, new_senior_dev.id].sort => 2,
                                        [junior_dev.id, new_senior_dev.id].sort => 3
                                      })
    end

    it 'updates only forward and backward relationships when adding an adjacency' do
      # Create a new career type and career
      new_career_type = create(:career_type, title: 'Data Science')
      create(:career, career_type: new_career_type, name: 'Data Scientist', level: 2)

      # Add adjacency between career_type and new_career_type
      create(:career_adjacency, career_type: career_type, adjacent: new_career_type)

      career_distance_service.recalculate_for_career(career)

      # Get all careers that should have updated relationships
      # Forward relationships: junior_dev -> mid_dev -> senior_dev and their adjacents
      # Backward relationships: senior_dev -> mid_dev -> junior_dev and their adjacents

      # Verify only the forward and backward relationships are updated
      expect(CareerHopDistance.where('career_a_id = ?', junior_dev.id)
      .where('updated_at > ?', 1.minute.ago)).to exist

      expect(CareerHopDistance.where('career_a_id = ?', mid_dev.id)
      .where('updated_at > ?', 1.minute.ago)).to exist

      expect(CareerHopDistance.where('career_b_id = ?', mid_dev.id)
          .where('updated_at > ?', 1.minute.ago)).to exist

      expect(CareerHopDistance.where('career_b_id = ?', senior_dev.id)
          .where('updated_at > ?', 1.minute.ago)).to exist

      expect(CareerHopDistance.where('career_b_id = ?', junior_devops.id)
          .where('updated_at > ?', 1.minute.ago)).to exist

      expect(CareerHopDistance.where('career_b_id = ?', mid_devops.id)
          .where('updated_at > ?', 1.minute.ago)).to exist
    end

    it 'maintains correct hop distances in forward and backward relationships' do
      # Add a new career and make it a successor
      new_senior_dev = create(:career, career_type: career_type, name: 'New Senior Developer', level: 3)
      create(:career_promotion, career: senior_dev, successor: new_senior_dev)

      career_distance_service.recalculate_for_career(new_senior_dev)

      # Verify forward relationships
      expect(CareerHopDistance.find_by(
        'career_a_id = ? AND career_b_id = ?',
        junior_dev.id, new_senior_dev.id
      ).hop_distance).to eq(3)

      # Verify backward relationships
      expect(CareerHopDistance.find_by(
               'career_a_id = ? AND career_b_id = ?',
               new_senior_dev.id, junior_dev.id
             )).to be_nil

      # Verify relationships between unaffected careers remain unchanged
      expect(CareerHopDistance.find_by(
        'career_a_id = ? AND career_b_id = ?',
        junior_devops.id, mid_devops.id
      ).hop_distance).to eq(1)
    end
  end
end
