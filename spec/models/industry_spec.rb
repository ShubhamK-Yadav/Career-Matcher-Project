# frozen_string_literal: true

# == Schema Information
#
# Table name: industries
#
#  id         :bigint           not null, primary key
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_industries_on_name  (name) UNIQUE
#
require 'rails_helper'

RSpec.describe Industry, type: :model do # rubocop:disable Metrics/BlockLength
  describe 'validations' do
    it 'is valid with a name' do
      industry = FactoryBot.build(:industry, name: 'Software Engineering')
      expect(industry).to be_valid
    end

    it 'is invalid without a name' do
      industry = FactoryBot.build(:industry, name: nil)
      expect(industry).to_not be_valid
      expect(industry.errors[:name]).to include("can't be blank")
    end
  end

  describe 'associations' do
    it 'has many career types' do
      industry = FactoryBot.create(:industry)
      career_type = FactoryBot.create(:career_type)
      career_type_2 = FactoryBot.create(:career_type)
      create(:industry_career, industry: industry, career_type: career_type)
      create(:industry_career, industry: industry, career_type: career_type_2)
      
      expect(industry.career_types).to contain_exactly(career_type, career_type_2)
    end
  end

  describe 'scopes' do
    let!(:software_industry) { FactoryBot.create(:industry, name: 'Software Engineering') }
    let!(:healthcare_industry) { FactoryBot.create(:industry, name: 'Healthcare') }
    let!(:tech_industry) { FactoryBot.create(:industry, name: 'Technology') }

    it 'can search for an industry by name' do
      expect(Industry.search_industry_by_name('Software')).to include(software_industry)
      expect(Industry.search_industry_by_name('Software')).to_not include(healthcare_industry)
    end
  end

  describe 'industry functionality' do
    let!(:industry) { FactoryBot.create(:industry, name: 'Technology') }

    it 'should have a name' do
      expect(industry.name).to eq('Technology')
    end

    it 'can be updated' do
      industry.update(name: 'Tech')
      expect(industry.name).to eq('Tech')
    end

    it 'can be destroyed' do
      expect { industry.destroy }.to change(Industry, :count).by(-1)
    end
  end

  describe 'industry search' do
    let!(:software_industry) { FactoryBot.create(:industry, name: 'Software Engineering') }
    let!(:healthcare_industry) { FactoryBot.create(:industry, name: 'Healthcare') }

    it 'returns industries matching search query' do
      expect(Industry.search_industry_by_name('Software')).to include(software_industry)
      expect(Industry.search_industry_by_name('Software')).to_not include(healthcare_industry)
    end

    it 'returns industries matching partial search' do
      expect(Industry.search_industry_by_name('Soft')).to include(software_industry)
      expect(Industry.search_industry_by_name('Soft')).to_not include(healthcare_industry)
    end
  end
end
