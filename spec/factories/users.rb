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
#  current_career_id      :bigint
#
# Indexes
#
#  index_users_on_career_goal_id        (career_goal_id)
#  index_users_on_current_career_id     (current_career_id)
#  index_users_on_email                 (email) UNIQUE
#  index_users_on_reset_password_token  (reset_password_token) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (career_goal_id => careers.id)
#  fk_rails_...  (current_career_id => careers.id)
#
FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "my.email.address#{n}@sheffield.ac.uk" }
    password { 'GenesysPassword1234' }
    password_confirmation { 'GenesysPassword1234' }
    role { 0 }
  end

  factory :normal_user, parent: :user do
    email { 'test_normal@sheffield.ac.uk' }
    role { 0 }
  end
  factory :reporter, parent: :user do
    email { 'test_reporter@sheffield.ac.uk' }
    role { 1 }
  end
  factory :owner, parent: :user do
    email { 'test_owner@sheffield.ac.uk' }
    role { 2 }
  end

  factory :paid_user, parent: :user do
    email { 'test_paid@sheffield.ac.uk' }
    role { 0 }
    user_type { 1 }
  end

  after(:build) do |user, _evaluator|
    user.define_singleton_method(:password_pwned?) { |_password| false }
  end
end
