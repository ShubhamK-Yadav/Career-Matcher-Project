# frozen_string_literal: true

# == Schema Information
#
# Table name: certificates
#
#  id            :bigint           not null, primary key
#  category      :string
#  description   :text
#  external_link :string
#  guide         :text
#  name          :string
#  related_areas :text
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#
FactoryBot.define do
  factory :certificate do
    name { 'test name' }
    category { 'test category' }
    description { 'test description' }
    external_link { 'test external_link' }
    guide { 'test guide' }
    related_areas { 'test related_areas' }
  end
end
