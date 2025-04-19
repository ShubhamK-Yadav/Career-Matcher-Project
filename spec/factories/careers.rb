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
FactoryBot.define do
  factory :career do
    name { 'Junior Software Engineer' }
    description { 'A Junior Role in software engineering' }
    level { 1 }
    salary_upper { 30_000 }
    salary_lower { 20_000 }
    association :career_type, factory: :software_developer_type

    # Add a callback to create associations if needed
    after(:create) do |career, evaluator|
      if evaluator.create_associations
        create(:career_sfia_skill, career: career, sfia_skill: create(:programming_skill))
        create(:career_qualification, career: career, qualification: create(:bachelors_honours_degree))
      end
    end

    transient do
      create_associations { false }
    end
  end

  factory :mid_level_devops, parent: :career do
    name { 'Mid Level DevOps Engineer' }
    description { 'A Mid Level Role in DevOps' }
    salary_upper { 40_000 }
    salary_lower { 30_000 }
    level { 2 }
    association :career_type, factory: :devops_engineer_type
  end

  factory :mid_level_career, parent: :career do
    name { 'Mid Level Software Engineer' }
    description { 'A Mid Level Role in software engineering' }
    level { 2 }
    salary_upper { 40_000 }
    salary_lower { 30_000 }
    association :career_type, factory: :software_developer_type

    # Add a callback to create associations if needed
    after(:create) do |career, evaluator|
      if evaluator.create_associations
        create(:mid_level_programming_skill, career: career, sfia_skill: create(:programming_skill))
        create(:career_qualification, career: career, qualification: create(:bachelors_honours_degree))
      end
    end

    transient do
      create_associations { false }
    end
  end

  factory :senior_career, parent: :career do
    name { 'Senior Software Engineer' }
    description { 'A Senior Role in software engineering' }
    level { 3 }
    salary_upper { 60_000 }
    salary_lower { 40_000 }
    association :career_type, factory: :software_developer_type
  end

  factory :head_of_engineering, parent: :career do
    name { 'Head of Engineering' }
    description { 'A Senior Leadership Role in Engineering' }
    level { 5 }
    salary_upper { 100_000 }
    salary_lower { 80_000 }
    association :career_type, factory: :department_manager_type
  end

  factory :researcher, parent: :career do
    name { 'Computer Science Research Associate' }
    description { 'A research role in computer science' }
    level { 3 }
    salary_upper { 60_000 }
    salary_lower { 40_000 }
    association :career_type, factory: :research_scientist_type
  end

  factory :junior_site_reliability_engineer, parent: :career do
    name { 'Junior Site Reliability Engineer' }
    description { 'A Junior Role in Site Reliability Engineering' }
    level { 1 }
    salary_upper { 35_000 }
    salary_lower { 25_000 }
    association :career_type, factory: :site_reliability_engineer_type
  end

  factory :data_scientist_career, parent: :career do
    name { 'Junior Data Scientist' }
    description { 'A Junior Role in data science' }
    level { 1 }
    salary_upper { 35_000 }
    salary_lower { 25_000 }
    association :career_type, factory: :data_scientist_type
  end

  factory :cybersecurity_career, parent: :career do
    name { 'Junior Cybersecurity Engineer' }
    description { 'A Junior Role in cybersecurity' }
    level { 1 }
    salary_upper { 32_000 }
    salary_lower { 22_000 }
    association :career_type, factory: :cybersecurity_type
  end

  factory :career_with_successor, parent: :career do
    name { 'Lead Software Engineer' }
    description { 'A Senior Role in software engineering' }
    level { 4 }
    salary_upper { 80_000 }
    salary_lower { 60_000 }
    association :career_type, factory: :software_developer_type
    after(:create) do |career|
      successor = Career.find_or_create_by(name: 'Head of Engineering') do |c|
        c.description = 'A Senior Leadership Role in Engineering'
        c.level = 5
        c.salary_upper = 100_000
        c.salary_lower = 80_000
        c.career_type = create(:department_manager_type)
      end
      CareerPromotion.find_or_create_by(career: career, successor: successor)
    end
  end
end
