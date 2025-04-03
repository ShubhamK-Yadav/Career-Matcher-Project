# frozen_string_literal: true

# == Schema Information
#
# Table name: careers
#
#  id             :bigint           not null, primary key
#  description    :text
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
      expect(mid_level_career.all_adjacent_careers).to contain_exactly(career, senior_career)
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
