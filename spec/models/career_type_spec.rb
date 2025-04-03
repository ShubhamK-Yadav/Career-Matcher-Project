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
  describe 'all_adjacent_careers' do
    let!(:career) { FactoryBot.create(:career) }
    let!(:mid_level_career) { FactoryBot.create(:mid_level_career) }
    let!(:senior_career) { FactoryBot.create(:senior_career) }
    let!(:special_career) { FactoryBot.create(:senior_career, name: 'Researcher') }

    before do
      create(:career_adjacency, career: career, adjacent: mid_level_career)
      create(:career_adjacency, career: mid_level_career, adjacent: senior_career)
    end

    it 'returns both adjacent and reverse adjacent careers' do
      expect(mid_level_career.adjacencies).to contain_exactly(career, senior_career)
    end

    it 'returns an empty array when there are no adjacencies' do
      expect(special_career.all_adjacent_careers).to be_empty
    end

    it 'does not duplicate careers in the result' do
      create(:career_adjacency, career: mid_level_career, adjacent: career)
      expect(mid_level_career.all_adjacent_careers).to contain_exactly(career, senior_career)
    end
  end
end
