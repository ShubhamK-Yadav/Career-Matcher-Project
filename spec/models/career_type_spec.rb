# frozen_string_literal: true

# == Schema Information
#
# Table name: career_types
#
#  id          :bigint           not null, primary key
#  description :text
#  title       :string
#
# Indexes
#
#  index_career_types_on_title  (title) UNIQUE
#
require 'rails_helper'

RSpec.describe CareerType, type: :model do
  describe 'validations' do
    it 'requires a title' do
      career_type = build(:career_type, title: nil)
      expect(career_type).not_to be_valid
      expect(career_type.errors[:title]).to include("can't be blank")
    end

    it 'requires a unique title' do
      create(:career_type, title: 'Software Engineer')
      career_type = build(:career_type, title: 'Software Engineer')
      expect(career_type).not_to be_valid
      expect(career_type.errors[:title]).to include('has already been taken')
    end
  end

  describe 'associations' do
    let(:career_type) { create(:career_type) }
    let(:career) { create(:career, career_type: career_type) }
    let(:industry) { create(:industry) }
    let(:industry_career) { create(:industry_career, career_type: career_type, industry: industry) }
    let(:adjacent_career_type) { create(:career_type) }
    let(:career_adjacency) { create(:career_adjacency, career_type: career_type, adjacent: adjacent_career_type) }

    it 'has many careers' do
      expect(career_type.careers).to include(career)
    end

    it 'has many industry_careers' do
      industry_career
      career_type.reload
      expect(career_type.industry_careers.map { |ic| [ic.industry_id, ic.career_type_id] })
        .to include([industry_career.industry_id, industry_career.career_type_id])
    end

    it 'has many industries through industry_careers' do
      # We need to call reload as the career_type object is declared before the industry_career is created
      industry_career
      career_type.reload
      expect(career_type.industries.map { |i| [i.id, i.name] }).to include([industry.id, industry.name])
    end

    it 'has many career_adjacencies' do
      expect(career_type.career_adjacencies).to include(career_adjacency)
    end

    it 'has many adjacent career types through career_adjacencies' do
      career_adjacency
      career_type.reload
      expect(career_type.career_types).to include(adjacent_career_type)
    end
  end

  describe '#adjacent_career_types' do
    let(:career_type) { create(:career_type) }
    let(:adjacent_career_type) { create(:career_type) }
    let!(:career_adjacency) { create(:career_adjacency, career_type: career_type, adjacent: adjacent_career_type) }

    it 'returns adjacent career types' do
      expect(career_type.adjacent_career_types).to include(adjacent_career_type)
    end
  end

  describe '.adjacent_to' do
    let(:career_type) { create(:career_type) }
    let(:adjacent_career_type) { create(:career_type) }
    let!(:career_adjacency) { create(:career_adjacency, career_type: career_type, adjacent: adjacent_career_type) }

    it 'includes career adjacencies and their adjacent career types' do
      result = CareerType.adjacent_to.find(career_type.id)
      expect(result.career_adjacencies).to include(career_adjacency)
      expect(result.career_adjacencies.first.adjacent).to eq(adjacent_career_type)
    end
  end

  describe 'dependent destroy' do
    let(:career_type) { create(:career_type) }
    let(:career) { create(:career, career_type: career_type) }
    let(:industry) { create(:industry) }
    let(:industry_career) { create(:industry_career, career_type: career_type, industry: industry) }
    let(:adjacent_career_type) { create(:career_type) }
    let!(:career_adjacency) { create(:career_adjacency, career_type: career_type, adjacent: adjacent_career_type) }

    it 'destroys associated careers' do
      career
      expect { career_type.destroy }.to change(Career, :count).by(-1)
    end

    it 'destroys associated industry_careers' do
      industry_career
      expect { career_type.destroy }.to change(IndustryCareer, :count).by(-1)
    end

    it 'destroys associated career_adjacencies' do
      career_adjacency
      expect { career_type.destroy }.to change(CareerAdjacency, :count).by(-1)
    end
  end

  describe 'all_adjacent_careers' do
    let!(:career_type) { create(:career_type) }
    let!(:mid_level_career_type) { create(:career_type) }
    let!(:senior_career_type) { create(:career_type) }
    let!(:special_career_type) { create(:career_type) }
    let!(:mid_level_adjacency) { create(:career_adjacency, career_type: career_type, adjacent: mid_level_career_type) }
    let!(:reverse_level_adjacency) do
      create(:career_adjacency, career_type: mid_level_career_type, adjacent: senior_career_type)
    end

    it 'returns only the adjacent career types map' do
      mid_level_adjacency
      reverse_level_adjacency
      mid_level_career_type.reload
      expect(mid_level_career_type.adjacent_career_types.map(&:id)).to contain_exactly(senior_career_type.id)
    end

    it 'returns an empty array when there are no adjacencies' do
      expect(special_career_type.adjacent_career_types).to be_empty
    end

    it 'does not duplicate career types in the result' do
      create(:career_adjacency, career_type: mid_level_career_type, adjacent: career_type)
      expect(mid_level_career_type.adjacent_career_types).to contain_exactly(career_type, senior_career_type)
    end
  end
end
