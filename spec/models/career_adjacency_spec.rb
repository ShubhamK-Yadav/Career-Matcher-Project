# frozen_string_literal: true

# == Schema Information
#
# Table name: career_adjacencies
#
#  id             :bigint           not null, primary key
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  adjacent_id    :bigint           not null
#  career_type_id :bigint           not null
#
# Indexes
#
#  index_career_adjacencies_on_adjacent_id                     (adjacent_id)
#  index_career_adjacencies_on_career_type_id                  (career_type_id)
#  index_career_adjacencies_on_career_type_id_and_adjacent_id  (career_type_id,adjacent_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (adjacent_id => career_types.id)
#  fk_rails_...  (career_type_id => career_types.id)
#
require 'rails_helper'

RSpec.describe CareerAdjacency, type: :model do
  describe 'validations' do
    let(:career_type) { create(:career_type) }
    let(:adjacent_career_type) { create(:career_type) }
    let(:career_adjacency) { build(:career_adjacency, career_type: career_type, adjacent: adjacent_career_type) }

    it 'requires career_type' do
      career_adjacency.career_type = nil
      expect(career_adjacency).not_to be_valid
      expect(career_adjacency.errors[:career_type]).to include('must exist')
    end

    it 'requires adjacent' do
      career_adjacency.adjacent = nil
      expect(career_adjacency).not_to be_valid
      expect(career_adjacency.errors[:adjacent]).to include('must exist')
    end

    it 'requires unique combination of career_type and adjacent' do
      create(:career_adjacency, career_type: career_type, adjacent: adjacent_career_type)
      expect(career_adjacency).not_to be_valid
      expect(career_adjacency.errors[:career_type_id]).to include('already has an adjacency in that direction')
    end

    it 'allows same career_type with different adjacent' do
      create(:career_adjacency, career_type: career_type, adjacent: create(:career_type))
      expect(career_adjacency).to be_valid
    end

    it 'allows same adjacent with different career_type' do
      create(:career_adjacency, career_type: create(:career_type), adjacent: adjacent_career_type)
      expect(career_adjacency).to be_valid
    end
  end

  describe 'associations' do
    let(:career_adjacency) { create(:career_adjacency) }

    it 'belongs to career_type' do
      expect(career_adjacency.career_type).to be_a(CareerType)
    end

    it 'belongs to adjacent career_type' do
      expect(career_adjacency.adjacent).to be_a(CareerType)
    end

    it 'has correct class name for adjacent' do
      expect(career_adjacency.adjacent.class).to eq(CareerType)
    end
  end
end
