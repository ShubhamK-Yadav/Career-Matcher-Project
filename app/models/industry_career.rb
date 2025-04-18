# frozen_string_literal: true

# == Schema Information
#
# Table name: industry_careers
#
#  id             :bigint           not null, primary key
#  career_type_id :bigint           not null
#  industry_id    :bigint           not null
#
# Indexes
#
#  index_industry_careers_on_industry_id_and_career_type_id  (industry_id,career_type_id)
#
class IndustryCareer < ApplicationRecord
  belongs_to :industry
  belongs_to :career_type
end
