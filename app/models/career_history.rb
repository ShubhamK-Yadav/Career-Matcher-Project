# frozen_string_literal: true

# == Schema Information
#
# Table name: career_histories
#
#  id         :bigint           not null, primary key
#  changed_at :datetime
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  career_id  :bigint           not null
#  user_id    :bigint           not null
#
# Indexes
#
#  index_career_histories_on_career_id  (career_id)
#  index_career_histories_on_user_id    (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (career_id => careers.id)
#  fk_rails_...  (user_id => users.id)
#
class CareerHistory < ApplicationRecord
  belongs_to :user
  belongs_to :career

  def self.ransackable_attributes(_auth_object = nil)
    %w[career_id changed_at created_at id updated_at user_id]
  end
end
