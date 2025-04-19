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
  has_many :careers, dependent: :destroy
  has_many :industry_careers, dependent: :delete_all
  has_many :industries, through: :industry_careers
  has_many :career_adjacencies, foreign_key: :career_type_id, dependent: :destroy
  has_many :reverse_career_adjacencies, foreign_key: :adjacent_id, class_name: 'CareerAdjacency', dependent: :destroy
  has_many :career_types, through: :career_adjacencies, source: :adjacent

  validates :title, presence: true, uniqueness: true

  def adjacent_career_types
    CareerType.where(id: career_adjacencies.pluck(:adjacent_id))
  end

  scope :adjacent_to, lambda {
    includes(:career_adjacencies)
      .includes(career_adjacencies: :adjacent)
  }

  def industry_pills
    IndustryPillsDecorator.new(self).render_industry_pills(industries)
  end
end
