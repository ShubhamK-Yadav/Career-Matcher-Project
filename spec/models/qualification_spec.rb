# frozen_string_literal: true

# == Schema Information
#
# Table name: qualifications
#
#  id              :bigint           not null, primary key
#  description     :text
#  education_level :integer
#  grade_format    :integer          not null
#  prefix          :string
#  title           :string
#
# Indexes
#
#  index_qualifications_on_education_level  (education_level)
#  index_qualifications_on_grade_format     (grade_format)
#  index_qualifications_on_prefix           (prefix)
#  index_qualifications_on_title            (title)
#
require 'rails_helper'

# RSpec.describe Qualification, type: :model do
#   pending "add some examples to (or delete) #{__FILE__}"
# end
