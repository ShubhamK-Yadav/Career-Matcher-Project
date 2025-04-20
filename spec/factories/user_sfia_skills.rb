# frozen_string_literal: true

# == Schema Information
#
# Table name: user_sfia_skills
#
#  id            :bigint           not null, primary key
#  sfia_level    :integer
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  sfia_skill_id :bigint           not null
#  user_id       :bigint           not null
#
# Indexes
#
#  index_user_sfia_skills_on_sfia_skill_id              (sfia_skill_id)
#  index_user_sfia_skills_on_user_id                    (user_id)
#  index_user_sfia_skills_on_user_id_and_sfia_skill_id  (user_id,sfia_skill_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (sfia_skill_id => sfia_skills.id)
#  fk_rails_...  (user_id => users.id)
#
FactoryBot.define do
  factory :user_sfia_skill do
    association :user
    association :sfia_skill
    sfia_level { rand(1..7) }
  end
end
