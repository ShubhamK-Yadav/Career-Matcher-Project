# frozen_string_literal: true

# == Schema Information
#
# Table name: sfia_skills
#
#  id          :bigint           not null, primary key
#  acronym     :string
#  description :text
#  link        :string
#  title       :string
#
# Indexes
#
#  index_sfia_skills_on_acronym  (acronym)
#  index_sfia_skills_on_title    (title)
#
FactoryBot.define do
  factory :sfia_skill do
    title { 'MyString' }
    acronym { 'MyString' }
    description { 'MyText' }
    link { 'MyString' }
  end
end
