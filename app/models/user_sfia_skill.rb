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
#  index_user_sfia_skills_on_id                         (id) UNIQUE
#  index_user_sfia_skills_on_sfia_skill_id              (sfia_skill_id)
#  index_user_sfia_skills_on_user_id                    (user_id)
#  index_user_sfia_skills_on_user_id_and_sfia_skill_id  (user_id,sfia_skill_id) UNIQUE
#
class UserSfiaSkill < ApplicationRecord
  belongs_to :user
  belongs_to :sfia_skill

  validates :user_id, uniqueness: { scope: :sfia_skill_id }
  validates :sfia_skill_id, uniqueness: { scope: :user_id, message: 'has already been added' }
  validates :sfia_level, presence: true, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 7 }
end
