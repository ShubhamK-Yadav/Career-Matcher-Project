# frozen_string_literal: true

# == Schema Information
#
# Table name: careers
#
#  id             :bigint           not null, primary key
#  description    :text
#  level          :integer
#  name           :string
#  salary_lower   :integer
#  salary_upper   :integer
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  career_type_id :bigint           not null
#
# Indexes
#
#  index_careers_on_career_type_id  (career_type_id)
#  index_careers_on_level           (level)
#
# Foreign Keys
#
#  fk_rails_...  (career_type_id => career_types.id)
#
class Career < ApplicationRecord
  belongs_to :career_type

  # Industry association - using the join table
  has_many :industry_career, dependent: :destroy

  # SFIA Skills association
  has_many :career_sfia_skills, dependent: :destroy
  has_many :sfia_skills, through: :career_sfia_skills

  # Qualifications association
  has_many :career_qualifications, dependent: :destroy
  has_many :qualifications, through: :career_qualifications

  has_many :career_promotions, foreign_key: :career_id, class_name: 'CareerPromotion', dependent: :destroy
  has_many :successors, through: :career_promotions, source: :successor

  has_many :reverse_career_promotions, foreign_key: :successor_id, class_name: 'CareerPromotion'
  has_many :predecessors, through: :reverse_career_promotions, source: :career

  has_many :career_adjacencies, foreign_key: :career_id, class_name: 'CareerAdjacency', dependent: :destroy
  has_many :adjacent_careers, through: :career_adjacencies, source: :adjacent

  has_many :reverse_career_adjacencies, foreign_key: :adjacent_id, class_name: 'CareerAdjacency', dependent: :destroy
  has_many :reverse_adjacent_careers, through: :reverse_career_adjacencies, source: :career

  has_many :bookmarks, dependent: :destroy
  has_many :bookmarked_by_users, through: :bookmarks, source: :user

  validates :name, :description, :salary_lower, :salary_upper, presence: true
  validates :salary_upper, comparison: { greater_than: :salary_lower }

  def all_adjacent_careers
    (adjacent_careers + reverse_adjacent_careers).uniq
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[created_at description id name career_type salary_lower salary_upper updated_at lower_name]
  end

  scope :matching_industry, lambda { |industry_id|
    where(id: Career
      .joins(career_type: :industry_careers)
      .where(industry_careers: { industry_id: industry_id })
      .select(:id))
  }

  scope :with_industries, lambda {
    joins(career_type: { industry_careers: :industry })
  }

  scope :regroup_industries, lambda {
    select('careers.*, json_agg(DISTINCT industries) AS industries')
      .group(:id)
  }

  def industry_objs
    attributes['industries'] || []
  end

  def industry_names
    industry_objs.map { |h| h['name'] }
  end

  ransacker :lower_name do
    Arel.sql('LOWER(name)')
  end
end
