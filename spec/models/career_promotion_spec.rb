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
  # pending "add some examples to (or delete) #{__FILE__}"
end
