# frozen_string_literal: true

# == Schema Information
#
# Table name: industries
#
#  id         :bigint           not null, primary key
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_industries_on_name  (name) UNIQUE
#
class Industry < ApplicationRecord
  has_many :industry_careers, dependent: :delete_all
  has_many :career_types, through: :industry_careers

  has_many :careers, through: :career_types
  has_many :jobs, dependent: :destroy

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  scope :search_industry_by_name, ->(name) { where('name LIKE ?', "%#{name}%") }

  scope :with_careers, lambda {
    joins(industry_careers: { career_type: :careers })
  }

  scope :regroup_careers, lambda {
    select('industries.*, json_agg(DISTINCT careers) AS careers')
      .group(:id)
  }
end
