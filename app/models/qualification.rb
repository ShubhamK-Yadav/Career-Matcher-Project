# frozen_string_literal: true

# == Schema Information
#
# Table name: qualifications
#
#  id              :bigint           not null, primary key
#  description     :text
#  education_level :integer
#  grade_format    :integer          not null
#  prefix          :string
#  title           :string
#
# Indexes
#
#  index_qualifications_on_education_level  (education_level)
#  index_qualifications_on_grade_format     (grade_format)
#  index_qualifications_on_prefix           (prefix)
#  index_qualifications_on_title            (title)
#
class Qualification < ApplicationRecord
  has_many :career_qualifications, dependent: :destroy
  has_many :careers, through: :career_qualifications
  has_many :user_qualifications, dependent: :destroy
  has_many :users, through: :user_qualifications
  has_many :job_qualifications, dependent: :destroy
  has_many :jobs, through: :job_qualifications

  validates :title, :prefix, :education_level, presence: true
  validates :grade_format, numericality: { only_integer: true }, presence: true

  # Grade boundaries defined by lowest grade for each classification
  GRADE_FORMATS = {
    # Percentage Grades
    # Effectively converts the grade to a percentage with map template
    0 => {
      0 => ->(g) { "#{g}%" }
    },
    # GCSE 9-1 Grades
    1 => {
      95 => '9',
      85 => '8',
      70 => '7',
      65 => '6',
      60 => '5',
      50 => '4',
      40 => '3',
      30 => '2',
      20 => '1',
      0 => 'U'
    },
    # GCSE/A-Level Letter Grades
    2 => {
      80 => 'A*',
      70 => 'A',
      62 => 'B',
      50 => 'C',
      45 => 'D',
      35 => 'E',
      25 => 'F',
      20 => 'G',
      0 => 'U'
    },
    # BTEC Distinction Grades
    3 => {
      80 => 'D*',
      70 => 'D',
      50 => 'M',
      30 => 'P',
      0 => 'F'
    },
    # Pass Fail Grades
    4 => {
      50 => 'Pass',
      0 => 'Fail'
    },
    # Degree Grades
    5 => {
      70 => 'First',
      60 => '2:1',
      50 => '2:2',
      40 => 'Third',
      0 => 'Fail'
    }
  }.freeze

  def self.education_level_name(level)
    case level
    when 0 then 'Professional Certifications'
    when 2 then 'GCSE'
    when 3 then 'A-Level/BTEC'
    when 6 then 'Bachelor\'s Degree'
    when 7 then 'Master\'s Degree'
    when 8 then 'Doctoral Degree'
    else "Level #{level}"
    end
  end

  # This had to be split into 2 functions as RuboCop had a Cyclomatic Complexity Error with the many if statements
  # and return branches
  def grade_text(grade)
    raise ArgumentError, 'Grade must be an integer' unless grade.is_a?(Integer)
    return 'Invalid grade' if grade.negative?

    format = GRADE_FORMATS[grade_format] || { 0 => 'Unknown format' }
    return format[0].call(grade) if grade_format.zero?

    lookup_grade(format, grade)
  end

  private

  def lookup_grade(format, grade)
    return 'Invalid grade' if grade.negative?
    return 'Invalid grade' if grade > 100

    format.find { |min_grade, _| grade >= min_grade }&.last || 'Invalid grade'
  end
end
