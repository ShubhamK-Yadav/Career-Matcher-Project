# frozen_string_literal: true

# == Schema Information
#
# Table name: careers
#
#  id             :bigint           not null, primary key
#  description    :text
#  job_count      :integer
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

  # Jobs association
  has_many :jobs, dependent: :delete_all

  # Industry association - using the join table
  # Has many industry_careers through career_type
  has_many :industry_careers, through: :career_type
  has_many :industries, through: :industry_careers

  # SFIA Skills association
  has_many :career_sfia_skills, dependent: :delete_all
  has_many :sfia_skills, through: :career_sfia_skills

  # Qualifications association
  has_many :career_qualifications, dependent: :delete_all
  has_many :qualifications, through: :career_qualifications

  # Career promotions
  has_many :career_promotions, foreign_key: :career_id, class_name: 'CareerPromotion', dependent: :delete_all
  has_many :successors, through: :career_promotions, source: :successor

  has_many :reverse_career_promotions, foreign_key: :successor_id, class_name: 'CareerPromotion', dependent: :delete_all
  has_many :predecessors, through: :reverse_career_promotions, source: :career

  # Career adjacencies
  has_many :career_adjacencies, through: :career_type
  has_many :adjacent_career_types, through: :career_adjacencies, source: :adjacent
  has_many :adjacent_careers, through: :adjacent_career_types, source: :careers

  # Bookmarks and users
  has_many :bookmarks, dependent: :delete_all
  has_many :users, through: :bookmarks

  accepts_nested_attributes_for :career_sfia_skills, allow_destroy: true
  accepts_nested_attributes_for :career_qualifications, allow_destroy: true

  validates :name, presence: true, uniqueness: true
  validates :description, presence: true
  validates :level, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :salary_lower, :salary_upper, presence: true
  validates :salary_upper,
            comparison: { greater_than_or_equal_to: :salary_lower,
                          message: 'must be greater than or equal to the lower salary bound' }

  # Custom Ransack sorters
  ransacker :average_salary do
    Arel.sql('(salary_lower + salary_upper) / 2')
  end

  ransacker :career_type_title do
    Arel.sql('career_types.title')
  end

  ransacker :industry_names do
    Arel.sql("string_agg(industries.name, ', ' ORDER BY industries.name)")
  end

  ransacker :lower_name do
    Arel.sql('LOWER(careers.name)')
  end

  ransacker :job_count do
    query = '(SELECT COUNT(jobs.id) FROM jobs WHERE jobs.career_id = careers.id)'
    Arel.sql(query)
  end

  def similar_level_adjacent_careers
    adjacent_careers.select { |career| career.level == level }
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[created_at description id name career_type salary_lower salary_upper updated_at lower_name job_count]
  end

  scope :matching_industry, lambda { |industry_id|
    where(id: Career
      .joins(career_type: :industry_careers)
      .where(industry_careers: { industry_id: industry_id })
      .select(:id))
  }

  # These are included to prevent N+1 queries, and make searching easier
  # although the json agg moves away from Rails format
  scope :with_industries, lambda {
    joins(career_type: { industry_careers: :industry })
  }

  scope :regroup_industries, lambda {
    select('careers.*, json_agg(DISTINCT industries) AS industries')
      .group(:id)
  }

  scope :order_by_level, -> { order(level: :asc) }
  scope :with_level, ->(level) { where(level: level) }

  scope :with_job_counts, lambda {
    select('careers.*, COUNT(jobs.id) as jobs_count')
      .left_joins(:jobs)
      .group('careers.id')
  }

  def industry_objs
    attributes['industries'] || []
  end

  def industry_names
    industry_objs.map { |h| h['name'] }
  end

  def salary_range
    return 'Not specified' if salary_lower.nil? || salary_upper.nil?

    # Format numbers with commas for thousands and add £ symbol
    "£#{salary_lower.to_s.reverse.gsub(/(\d{3})(?=\d)/,
                                       '\\1,').reverse} - £#{salary_upper.to_s.reverse.gsub(/(\d{3})(?=\d)/,
                                                                                            '\\1,').reverse}"
  end

  def next_level_careers
    successors.where('level > ?', level)
  end

  def job_count
    if attributes['jobs_count'].present?
      attributes['jobs_count']
    else
      Job.where(career_id: id).count
    end
  end
end
