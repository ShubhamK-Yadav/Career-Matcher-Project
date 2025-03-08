# frozen_string_literal: true

# == Schema Information
#
# Table name: careers
#
#  id           :bigint           not null, primary key
#  description  :text
#  industry     :string
#  name         :string
#  salary_lower :integer
#  salary_upper :integer
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
FactoryBot.define do
  factory :career do
    name { 'MyString' }
    description { 'MyText' }
    industry { 'MyString' }
    salaryUpper { 1 }
    salaryLower { 1 }
  end
end
