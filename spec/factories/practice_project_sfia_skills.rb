# frozen_string_literal: true

# == Schema Information
#
# Table name: practice_project_sfia_skills
#
#  id                  :bigint           not null, primary key
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  practice_project_id :bigint           not null
#  sfia_skill_id       :bigint           not null
#
# Indexes
#
#  index_practice_project_sfia_skills_on_practice_project_id  (practice_project_id)
#  index_practice_project_sfia_skills_on_sfia_skill_id        (sfia_skill_id)
#
# Foreign Keys
#
#  fk_rails_...  (practice_project_id => practice_projects.id)
#  fk_rails_...  (sfia_skill_id => sfia_skills.id)
#
FactoryBot.define do
  factory :practice_project_sfia_skill do
    association :practice_project
    association :sfia_skill
  end
end
