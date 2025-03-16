# frozen_string_literal: true

# == Schema Information
#
# Table name: careers
#
#  id           :bigint           not null, primary key
#  description  :text
#  name         :string
#  salary_lower :integer
#  salary_upper :integer
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  industry_id  :bigint           not null
#
# Indexes
#
#  index_careers_on_industry_id  (industry_id)
#
# Foreign Keys
#
#  fk_rails_...  (industry_id => industries.id)
#
FactoryBot.define do # rubocop:disable Metrics/BlockLength
  factory :career do
    name { 'Junior Software Engineer' }
    description { 'A Junior Role' }
    industry factory: :industry
    salary_upper { 30_000 }
    salary_lower { 20_000 }
  end

  factory :mid_level_career, parent: :career do
    name { 'Mid Level Software Engineer' }
    description { 'A Mid Level Role' }
    salary_upper { 40_000 }
    salary_lower { 30_000 }
  end

  factory :senior_career, parent: :career do
    name { 'Senior Software Engineer' }
    description { 'A senior Role' }
    salary_upper { 60_000 }
    salary_lower { 40_000 }
  end

  factory :researcher, parent: :career do
    name { 'Computer Science Research Associate' }
    description { 'A senior Role' }
    salary_upper { 60_000 }
    salary_lower { 40_000 }
  end

  factory :career_with_successor, parent: :career do
    name { 'Junior Level DevOps Engineer' }
    description { 'A Junior Role' }
    salary_upper { 30_000 }
    salary_lower { 20_000 }

    after(:create) do |career|
      successor = create(:mid_level_career, name: 'Mid Level DevOps Engineer', description: 'A Mid Level Role')
      create(:career_promotion, career: career, successor: successor)
    end
  end

  factory :career_with_adjacent, parent: :career do
    name { 'Junior Level DevOps Engineer' }
    description { 'A Junior Role' }
    salary_upper { 30_000 }
    salary_lower { 20_000 }

    after(:create) do |career|
      adjacent = create(:career, name: 'Site Reliability Engineer')
      create(:career_adjacency, career: career, adjacent: adjacent)
    end
  end
end
