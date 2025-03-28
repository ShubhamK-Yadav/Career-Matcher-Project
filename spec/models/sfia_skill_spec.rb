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
require 'rails_helper'

RSpec.describe SfiaSkill, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
