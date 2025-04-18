# frozen_string_literal: true

# == Schema Information
#
# Table name: qualifications
#
#  id              :bigint           not null, primary key
#  description     :text
#  education_level :integer
#  prefix          :string
#  title           :string
#
# Indexes
#
#  index_qualifications_on_education_level  (education_level)
#  index_qualifications_on_prefix           (prefix)
#  index_qualifications_on_title            (title)
#
class Qualification < ApplicationRecord
  has_many :career_qualifications, dependent: :destroy
  has_many :careers, through: :career_qualifications

  validates :title, :prefix, :education_level, presence: true
end
