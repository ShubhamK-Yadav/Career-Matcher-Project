# frozen_string_literal: true

# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  bio                    :text
#  current_sign_in_at     :datetime
#  current_sign_in_ip     :string
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  failed_attempts        :integer          default(0), not null
#  last_sign_in_at        :datetime
#  last_sign_in_ip        :string
#  location               :string
#  locked_at              :datetime
#  name                   :string
#  remember_created_at    :datetime
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  role                   :integer          default("normal")
#  sign_in_count          :integer          default(0), not null
#  unlock_token           :string
#  user_type              :integer          default("free"), not null
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  career_goal_id         :bigint
#  career_id              :bigint
#
# Indexes
#
#  index_users_on_career_goal_id        (career_goal_id)
#  index_users_on_career_id             (career_id)
#  index_users_on_email                 (email) UNIQUE
#  index_users_on_reset_password_token  (reset_password_token) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (career_goal_id => careers.id)
#  fk_rails_...  (career_id => careers.id)
#
class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :lockable, :trackable,
         :secure_validatable, :pwned_password

  enum role: { normal: 0, reporter: 1, product_owner: 2 }
  enum user_type: { free: 0, paid: 1 }

  belongs_to :career, optional: true
  belongs_to :career_goal, class_name: 'Career', optional: true

  has_many :user_sfia_skills, dependent: :destroy
  has_many :sfia_skills, through: :user_sfia_skills
  accepts_nested_attributes_for :user_sfia_skills, allow_destroy: true

  has_many :user_qualifications, dependent: :destroy
  has_many :qualifications, through: :user_qualifications
  accepts_nested_attributes_for :user_qualifications, allow_destroy: true

  has_many :mock_interviews
  has_many :bookmarks, dependent: :destroy
  has_many :bookmarked_careers, through: :bookmarks, source: :career

  validates :email,
            presence: true,
            uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP, message: 'must be a valid email address' }

  belongs_to :current_career, class_name: 'Career', optional: true
  belongs_to :career_goal, class_name: 'Career', optional: true

  def self.conversion_rate
    free_users = where(user_type: 'free').count
    paid_users = where(user_type: 'paid').count
    return 0 if User.count.zero?

    ((paid_users.to_f / (free_users + paid_users)) * 100).round(2)
  end

  def self.visitor_to_user_conversion_rate
    total_visitors = GeolocationVisit.count
    total_users = User.count
    return 0 if total_visitors.zero?

    ((total_users.to_f / total_visitors) * 100).round(2)
  end
end
