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
class Career < ApplicationRecord # rubocop:disable Metrics/ClassLength
  belongs_to :career_type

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

  # Hop distances
  has_many :hop_distances_as_a, class_name: 'CareerHopDistance', foreign_key: :career_a_id, dependent: :destroy
  has_many :hop_distances_as_b, class_name: 'CareerHopDistance', foreign_key: :career_b_id, dependent: :destroy

  accepts_nested_attributes_for :career_sfia_skills, allow_destroy: true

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
    %w[created_at description id name career_type salary_lower salary_upper updated_at lower_name job_count
       hop_distance]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[adjacent_career_types adjacent_careers bookmarks career_adjacencies career_promotions
       career_qualifications career_sfia_skills career_type hop_distances_as_a
       hop_distances_as_b industries industry_careers predecessors qualifications
       reverse_career_promotions sfia_skills successors users]
  end

  # Scope for getting careers that match an industry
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

  # Scope to regroup industries into a json array, to be used in combination with the
  # with_industries or matching_industry scopes
  scope :regroup_industries, lambda {
    select('careers.*, json_agg(DISTINCT industries) AS industries')
      .group(Arel.sql('careers.id'))
  }

  scope :order_by_level, -> { order(level: :asc) }
  scope :with_level, ->(level) { where(level: level) }

  # This scope code isn't ideal for using manual queries but it works for using two joins for same table
  scope :with_hop_distances, lambda { |current_career_id|
    if current_career_id
      joins('LEFT JOIN career_hop_distances ON (careers.id = career_hop_distances.career_a_id AND ' \
            'career_hop_distances.career_b_id = :current_id) OR (careers.id = career_hop_distances.career_b_id AND ' \
            'career_hop_distances.career_a_id = :current_id)', current_id: current_career_id)
        .select(
          'careers.*',
          # The coalesce basically returns the first non null value in the list,
          # so we get the career_hop_distance which if null is replaced with -1
          # This is done inside the SQL so we can reduce amount of queries
          Arel::Nodes::NamedFunction.new('coalesce', [
                                           Arel::Nodes::SqlLiteral.new('career_hop_distances.hop_distance'),
                                           Arel::Nodes::SqlLiteral.new('-1')
                                         ]).as('hop_distance')
        )
        .group('careers.id, career_hop_distances.hop_distance')
    else
      select('careers.*, -1 as hop_distance')
    end
  }

  # Joins dont have parameters, so we dont use direct user intput so safe from sql injection
  scope :with_hop_distances_for_sort, lambda { |current_career_id|
    # We can't sort hop distances without a current career id, otherwise we just get all careers
    if current_career_id
      # Performs a left join between the career table and the career_hop_distances table,
      # which joins with an or between two columns
      # This is easier to write in SQL than in rails
      joins('LEFT JOIN career_hop_distances ON (careers.id = career_hop_distances.career_a_id AND ' \
            "career_hop_distances.career_b_id = #{current_career_id}) OR (careers.id = " \
            "career_hop_distances.career_b_id AND career_hop_distances.career_a_id = #{current_career_id})")
        .select(
          'careers.*',
          # The coalesce basically returns the first non null value in the list,
          # so we get the career_hop_distance which if null is replaced with -1
          # This is done inside the SQL so we can reduce amount of queries
          Arel::Nodes::NamedFunction.new('coalesce', [
                                           Arel::Nodes::SqlLiteral.new('career_hop_distances.hop_distance'),
                                           Arel::Nodes::SqlLiteral.new('-1')
                                         ]).as('hop_distance')
        )
        .group('careers.id, career_hop_distances.hop_distance')
    else
      all
    end
  }

  scope :sorted_by_hop_distance, lambda { |current_career_id, direction = 'asc'|
    return all unless current_career_id

    with_hop_distances(current_career_id)
      .order(
        # These case statements replace result values of -1 with 99999,
        # and still allow us to perform the search without leaving SQL
        Arel::Nodes::Case.new
          .when(Arel::Nodes::SqlLiteral.new('hop_distance = -1'))
          .then(Arel::Nodes::SqlLiteral.new('999999'))
          .else(Arel::Nodes::SqlLiteral.new('hop_distance'))
          .send(direction == 'desc' ? :desc : :asc)
      )
  }

  # This scope code isn't ideal for using manual queries but it works for using two joins for same table
  scope :with_hop_distances, lambda { |current_career_id|
    if current_career_id
      joins('LEFT JOIN career_hop_distances ON (careers.id = career_hop_distances.career_a_id AND ' \
            'career_hop_distances.career_b_id = :current_id) OR (careers.id = career_hop_distances.career_b_id AND ' \
            'career_hop_distances.career_a_id = :current_id)', current_id: current_career_id)
        .select(
          'careers.*',
          # The coalesce basically returns the first non null value in the list,
          # so we get the career_hop_distance which if null is replaced with -1
          # This is done inside the SQL so we can reduce amount of queries
          Arel::Nodes::NamedFunction.new('coalesce', [
                                           Arel::Nodes::SqlLiteral.new('career_hop_distances.hop_distance'),
                                           Arel::Nodes::SqlLiteral.new('-1')
                                         ]).as('hop_distance')
        )
        .group('careers.id, career_hop_distances.hop_distance')
    else
      select('careers.*, -1 as hop_distance')
    end
  }

  # Joins dont have parameters, so we dont use direct user intput so safe from sql injection
  scope :with_hop_distances_for_sort, lambda { |current_career_id|
    # We can't sort hop distances without a current career id, otherwise we just get all careers
    if current_career_id
      # Performs a left join between the career table and the career_hop_distances table,
      # which joins with an or between two columns
      # This is easier to write in SQL than in rails
      joins('LEFT JOIN career_hop_distances ON (careers.id = career_hop_distances.career_a_id AND ' \
            "career_hop_distances.career_b_id = #{current_career_id}) OR (careers.id = " \
            "career_hop_distances.career_b_id AND career_hop_distances.career_a_id = #{current_career_id})")
        .select(
          'careers.*',
          # The coalesce basically returns the first non null value in the list,
          # so we get the career_hop_distance which if null is replaced with -1
          # This is done inside the SQL so we can reduce amount of queries
          Arel::Nodes::NamedFunction.new('coalesce', [
                                           Arel::Nodes::SqlLiteral.new('career_hop_distances.hop_distance'),
                                           Arel::Nodes::SqlLiteral.new('-1')
                                         ]).as('hop_distance')
        )
        .group('careers.id, career_hop_distances.hop_distance')
    else
      all
    end
  }

  scope :sorted_by_hop_distance, lambda { |current_career_id, direction = 'asc'|
    return all unless current_career_id

    with_hop_distances(current_career_id)
      .order(
        # These case statements replace result values of -1 with 99999,
        # and still allow us to perform the search without leaving SQL
        Arel::Nodes::Case.new
          .when(Arel::Nodes::SqlLiteral.new('hop_distance = -1'))
          .then(Arel::Nodes::SqlLiteral.new('999999'))
          .else(Arel::Nodes::SqlLiteral.new('hop_distance'))
          .send(direction == 'desc' ? :desc : :asc)
      )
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
    "£#{salary_lower.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse} - " \
      "£#{salary_upper.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse}"
  end

  def next_level_careers
    successors.where('level > ?', level)
  end

  def job_count
    # Assuming you have a Job model that has a career_id column
    Job.where(career_id: id).count
  end

  ransacker :hop_distance do |parent|
    # Only apply hop distance sorting if there's a current user
    if parent.table[:current_user_id].present?
      # The cases are done to return the sort criteria which is hop_distance after some
      # preconversion has occured. This is done in SQL so ransacker can be used same as other columns
      Arel::Nodes::Case.new
                       .when(Arel::Nodes::SqlLiteral.new('hop_distance = -1'))
                       .then(Arel::Nodes::SqlLiteral.new('999999'))
                       .else(Arel::Nodes::SqlLiteral.new('hop_distance'))
    else
      Arel::Nodes::SqlLiteral.new('0')
    end
  end

<<<<<<< Updated upstream
=======
  ransacker :hop_distance do |parent|
    # Only apply hop distance sorting if there's a current user
    if parent.table[:current_user_id].present?
      # The cases are done to return the sort criteria which is hop_distance after some
      # preconversion has occured. This is done in SQL so ransacker can be used same as other columns
      Arel::Nodes::Case.new
                       .when(Arel::Nodes::SqlLiteral.new('hop_distance = -1'))
                       .then(Arel::Nodes::SqlLiteral.new('999999'))
                       .else(Arel::Nodes::SqlLiteral.new('hop_distance'))
    else
      Arel::Nodes::SqlLiteral.new('0')
    end
  end

>>>>>>> Stashed changes
  after_save :enqueue_hop_distance_update
  after_destroy :enqueue_hop_distance_update

  # Gets the hop distance between two careers from the GraphHopDistance table
  def hop_distance_to(other_career)
    return 0 if id == other_career.id

    find_in_memory_distance(other_career) || find_database_distance(other_career) || -1
  end

  def self.sort_by_hop_distance(careers, current_career_id, direction = 'asc')
    return careers unless current_career_id

    # Get careers with hop distances included in a single query
    careers_with_hops = with_hop_distances(current_career_id)
                        .where(id: careers.pluck(:id))

    # Map to [career, sort_value] pairs for sorting
    sorted_pairs = careers_with_hops.map do |career|
      hop_distance = career.attributes['hop_distance'] || -1
      sort_value = hop_distance == -1 ? Float::INFINITY : hop_distance
      [career, sort_value]
    end

    # Sort by hop distance
    sorted_pairs.sort_by! { |_, hop| direction == 'desc' ? -hop : hop }

    # Extracts just the career objects in the sorted order
    sorted_pairs.map(&:first)
  end

  private

  def find_in_memory_distance(other_career)
    return nil unless hop_distances_as_a.loaded? || hop_distances_as_b.loaded?

    distance = hop_distances_as_a.find { |d| d.career_b_id == other_career.id } ||
               hop_distances_as_b.find { |d| d.career_a_id == other_career.id }

    distance&.hop_distance
  end

  def find_database_distance(other_career)
    distance = CareerHopDistance.find_by(
      '(career_a_id = ? AND career_b_id = ?) OR (career_a_id = ? AND career_b_id = ?)',
      id, other_career.id, other_career.id, id
    )

    distance&.hop_distance
  end

  # Uses the CareerHopDistanceUpdateJob to update the hop distances for a career
  # Remember this will only be a 2N change, as otherwise if we performed a full update
  # we would be performing N^2 updates
  # And also temporarily break the graph page/hop functionality, so we choose not to do a full update
  # to protect user experience
  def enqueue_hop_distance_update
    CareerHopDistanceUpdateJob.perform_later(id)
  end

  def update_related_hop_distances
    # When a career is destroyed, update all careers that were connected to it
    affected_career_ids = (successors + predecessors + adjacent_careers).uniq.map(&:id)
    CareerHopDistanceUpdateJob.perform_later(affected_career_ids)
  end
end
