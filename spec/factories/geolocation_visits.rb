# frozen_string_literal: true

# == Schema Information
#
# Table name: geolocation_visits
#
#  id         :bigint           not null, primary key
#  country    :string
#  visits     :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
FactoryBot.define do
  factory :geolocation_visit do
    country { 'MyString' }
    visits { 1 }
  end
end
