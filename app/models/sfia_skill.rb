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
#  index_sfia_skills_on_link     (link) UNIQUE
#  index_sfia_skills_on_title    (title)
#
class SfiaSkill < ApplicationRecord
  has_many :career_sfia_skills, dependent: :delete_all
  has_many :careers, through: :career_sfia_skills

  has_many :user_sfia_skills, dependent: :destroy
  has_many :users, through: :user_sfia_skills

  has_many :practice_project_sfia_skills, dependent: :destroy
  has_many :practice_projects, through: :practice_project_sfia_skills

  has_many :job_sfia_skills, dependent: :destroy
  has_many :jobs, through: :job_sfia_skills

  validates :title, presence: true
  validates :acronym, presence: { message: 'is required' }, length: { is: 4, message: 'must be exactly 4 characters' }
  validates :link,
            presence: true,
            format: {
              with: %r{\Ahttps://sfia-online\.org/en/.*\z},
              message: 'must start with https://sfia-online.org/en/'
            },
            uniqueness: { case_sensitive: false, message: 'has already been taken' }
  validates :time_estimation_in_weeks, presence: true, numericality: { greater_than: 1, only_integer: true }

  def self.total_time_estimation_in_weeks(skills)
    total_time_estimation = skills.sum(&:time_estimation_in_weeks)

    "#{total_time_estimation} weeks"
  end
end
