# frozen_string_literal: true

# == Schema Information
#
# Table name: career_sfia_skills
#
#  sfia_level    :integer
#  career_id     :bigint           not null
#  sfia_skill_id :bigint           not null
#
# Indexes
#
#  index_career_sfia_skills_on_career_id_and_sfia_skill_id  (career_id,sfia_skill_id)
#  index_career_sfia_skills_on_sfia_level                   (sfia_level)
#
FactoryBot.define do
  factory :career_sfia_skill do
    career { nil }
    sfia_skill { nil }
    sfia_level { 1 }
  end
end
