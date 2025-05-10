# frozen_string_literal: true

# == Schema Information
#
# Table name: practice_projects
#
#  id          :bigint           not null, primary key
#  description :string
#  name        :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
class PracticeProject < ApplicationRecord
  has_many :practice_project_sfia_skills, dependent: :destroy
  has_many :sfia_skills, through: :practice_project_sfia_skills
end
