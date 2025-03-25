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
  # pending "add some examples to (or delete) #{__FILE__}"
end
