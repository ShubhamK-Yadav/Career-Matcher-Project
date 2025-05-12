# frozen_string_literal: true

# == Schema Information
#
# Table name: sfia_skills
#
#  id                       :bigint           not null, primary key
#  acronym                  :string
#  description              :text
#  link                     :string
#  time_estimation_in_weeks :integer
#  title                    :string
#
# Indexes
#
#  index_sfia_skills_on_acronym  (acronym)
#  index_sfia_skills_on_title    (title)
#
class SfiaSkill < ApplicationRecord
  has_many :career_sfia_skills, dependent: :delete_all
  has_many :careers, through: :career_sfia_skills

  has_many :user_sfia_skills, dependent: :destroy
  has_many :users, through: :user_sfia_skills

  has_many :practice_project_sfia_skills, dependent: :destroy
  has_many :practice_projects, through: :practice_project_sfia_skills

  validates :title, :acronym, :time_estimation_in_weeks, presence: true

  def self.total_time_estimation_in_weeks(skills)
    puts "Calculating total time estimation in weeks for skills: #{skills.inspect}"
    total_time_estimation = skills.sum(&:time_estimation_in_weeks)

    "#{total_time_estimation} weeks"
  end
end
