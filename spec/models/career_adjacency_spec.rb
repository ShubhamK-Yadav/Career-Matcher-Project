# frozen_string_literal: true

# == Schema Information
#
# Table name: career_adjacencies
#
#  id          :bigint           not null, primary key
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  adjacent_id :bigint           not null
#  career_id   :bigint           not null
#
# Indexes
#
#  index_career_adjacencies_on_adjacent_id  (adjacent_id)
#  index_career_adjacencies_on_career_id    (career_id)
#
# Foreign Keys
#
#  fk_rails_...  (adjacent_id => careers.id)
#  fk_rails_...  (career_id => careers.id)
#
require 'rails_helper'

RSpec.describe CareerAdjacency, type: :model do
  # pending "add some examples to (or delete) #{__FILE__}"
end
