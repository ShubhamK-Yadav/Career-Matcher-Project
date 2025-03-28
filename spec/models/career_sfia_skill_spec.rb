# frozen_string_literal: true

# == Schema Information
#
# Table name: career_sfia_skills
#
#  sfia_level    :integer
#  career_id     :bigint           not null
#  sfia_skill_id :bigint           not null
#
# Indexes
#
#  index_career_sfia_skills_on_career_id_and_sfia_skill_id  (career_id,sfia_skill_id)
#  index_career_sfia_skills_on_sfia_level                   (sfia_level)
#
require 'rails_helper'

RSpec.describe CareerSfiaSkill, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
