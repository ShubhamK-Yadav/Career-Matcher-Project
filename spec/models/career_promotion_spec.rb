# frozen_string_literal: true

# == Schema Information
#
# Table name: career_promotions
#
#  id           :bigint           not null, primary key
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  career_id    :bigint           not null
#  successor_id :bigint           not null
#
# Indexes
#
#  index_career_promotions_on_career_id     (career_id)
#  index_career_promotions_on_successor_id  (successor_id)
#
# Foreign Keys
#
#  fk_rails_...  (career_id => careers.id)
#  fk_rails_...  (successor_id => careers.id)
#
require 'rails_helper'

RSpec.describe CareerPromotion, type: :model do
  it 'validates uniqueness of career_id scoped to successor_id' do
    software_developer_type = FactoryBot.create(:software_developer_type)
    career = FactoryBot.create(:career, career_type: software_developer_type)
    successor = FactoryBot.create(:mid_level_career, career_type: software_developer_type)
    FactoryBot.create(:career_promotion, career: career, successor: successor)
    duplicate = FactoryBot.build(:career_promotion, career: career, successor: successor)
    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:career_id]).to include('already has this successor')
  end
end
