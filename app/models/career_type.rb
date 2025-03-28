# frozen_string_literal: true

# == Schema Information
#
# Table name: career_types
#
#  id          :bigint           not null, primary key
#  description :text
#  title       :string
#
# Indexes
#
#  index_career_types_on_title  (title) UNIQUE
#
class CareerType < ApplicationRecord
  has_many :careers
  has_many :industry_careers, dependent: :destroy
  has_many :industries, through: :industry_careers
  validates :title, presence: true, uniqueness: true
end
