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
FactoryBot.define do
  factory :career_type do
    title { 'MyString' }
    description { 'MyText' }
  end
end
