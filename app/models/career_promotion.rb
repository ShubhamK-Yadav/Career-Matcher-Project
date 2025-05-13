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
class CareerPromotion < ApplicationRecord
  belongs_to :career
  belongs_to :successor, class_name: 'Career'

  validates :career_id, uniqueness: { scope: :successor_id, message: 'already has this successor' }
end
