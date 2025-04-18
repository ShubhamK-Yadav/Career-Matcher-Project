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
FactoryBot.define do
  factory :career_adjacency do
    association :career_type
    association :adjacent, factory: :career_type
  end

  factory :devops_software_engineer_adjacency, parent: :career_adjacency do
    association :career_type, factory: :devops_engineer_type
    association :adjacent, factory: :software_developer_type
  end
end
