# frozen_string_literal: true

# == Schema Information
#
# Table name: career_adjacencies
#
#  id               :bigint      not null, primary key
#  created_at       :datetime    not null
#  updated_at       :datetime    not null
#  adjacent_id      :bigint      not null
#  career_type_id   :bigint      not null
#
# Indexes
#
#  index_career_adjacencies_on_adjacent_id  (adjacent_id)
#  index_career_adjacencies_on_career_type_id    (career_type_id)
#
# Foreign Keys
#
#  fk_rails_...  (adjacent_id => career_types.id)
#  fk_rails_...  (career_type_id => career_types.id)
#
FactoryBot.define do
  factory :career_adjacency do
    career_type { nil }
    adjacent { nil }
  end

  factory :devops_sre_adjacency, parent: :career_adjacency do
    career_type { create(:devops_engineer_type) }
    adjacent { create(:site_reliability_engineer_type) }
  end

  factory :sre_devops_adjacency, parent: :career_adjacency do
    career_type { create(:site_reliability_engineer_type) }
    adjacent { create(:devops_engineer_type) }
  end

  factory :sre_software_engineer_adjacency, parent: :career_adjacency do
    career_type { create(:site_reliability_engineer_type) }
    adjacent { create(:software_developer_type) }
  end

  factory :cyber_security_software_engineer_adjacency, parent: :career_adjacency do
    career_type { create(:cyber_security_engineer_type) }
    adjacent { create(:software_developer_type) }
  end

  factory :devops_software_engineer_adjacency, parent: :career_adjacency do
    career_type { create(:devops_engineer_type) }
    adjacent { create(:software_developer_type) }
  end
  
end
