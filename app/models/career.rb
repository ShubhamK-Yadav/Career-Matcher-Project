# frozen_string_literal: true

# == Schema Information
#
# Table name: careers
#
#  id           :bigint           not null, primary key
#  description  :text
#  name         :string
#  salary_lower :integer
#  salary_upper :integer
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  industry_id  :bigint           not null
#
# Indexes
#
#  index_careers_on_industry_id  (industry_id)
#
# Foreign Keys
#
#  fk_rails_...  (industry_id => industries.id)
#
class Career < ApplicationRecord
  belongs_to :industry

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
    %w[created_at description id industry name salary_lower salary_upper updated_at lower_name]
  end

  ransacker :lower_name do
    Arel.sql('LOWER(name)')
  end
end
