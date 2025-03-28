# frozen_string_literal: true

# == Schema Information
#
# Table name: qualifications
#
#  id              :bigint           not null, primary key
#  description     :text
#  education_level :integer
#  prefix          :string
#  title           :string
#
# Indexes
#
#  index_qualifications_on_education_level  (education_level)
#  index_qualifications_on_prefix           (prefix)
#  index_qualifications_on_title            (title)
#
FactoryBot.define do
  factory :qualification do
    title { 'MyString' }
    prefix { 'MyString' }
    description { 'MyText' }
    education_level { 1 }
  end
end
