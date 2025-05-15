# frozen_string_literal: true

# == Schema Information
#
# Table name: user_sfia_skills
#
#  id            :bigint           not null, primary key
#  sfia_level    :integer
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  sfia_skill_id :bigint           not null
#  user_id       :bigint           not null
#
# Indexes
#
#  index_user_sfia_skills_on_sfia_skill_id              (sfia_skill_id)
#  index_user_sfia_skills_on_user_id                    (user_id)
#  index_user_sfia_skills_on_user_id_and_sfia_skill_id  (user_id,sfia_skill_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (sfia_skill_id => sfia_skills.id)
#  fk_rails_...  (user_id => users.id)
#
require 'rails_helper'

RSpec.describe UserSfiaSkill, type: :model do
  describe 'validations' do
    let(:user) { create(:user) }
    let(:sfia_skill) { create(:sfia_skill, acronym: 'ABCD', title: 'Programming', link: 'https://sfia-online.org/en/programming') }
    

    it 'is valid with valid attributes' do
      user_sfia_skill = build(:user_sfia_skill, user: user, sfia_skill: sfia_skill, sfia_level: 4)
      expect(user_sfia_skill).to be_valid
    end

    it 'is invalid without a sfia_level' do
      user_sfia_skill = build(:user_sfia_skill, user: user, sfia_skill: sfia_skill, sfia_level: nil)
      expect(user_sfia_skill).not_to be_valid
      expect(user_sfia_skill.errors[:sfia_level]).to include("can't be blank")
    end

    it 'is invalid with a sfia_level less than 1' do
      user_sfia_skill = build(:user_sfia_skill, user: user, sfia_skill: sfia_skill, sfia_level: 0)
      expect(user_sfia_skill).not_to be_valid
      expect(user_sfia_skill.errors[:sfia_level]).to include('must be greater than or equal to 1')
    end

    it 'is invalid with a sfia_level greater than 7' do
      user_sfia_skill = build(:user_sfia_skill, user: user, sfia_skill: sfia_skill, sfia_level: 8)
      expect(user_sfia_skill).not_to be_valid
      expect(user_sfia_skill.errors[:sfia_level]).to include('must be less than or equal to 7')
    end

    it 'is invalid with a non-integer sfia_level' do
      user_sfia_skill = build(:user_sfia_skill, user: user, sfia_skill: sfia_skill, sfia_level: 3.5)
      expect(user_sfia_skill).not_to be_valid
      expect(user_sfia_skill.errors[:sfia_level]).to include('must be an integer')
    end

    it 'is invalid with duplicate user_id and sfia_skill_id' do
      create(:user_sfia_skill, user: user, sfia_skill: sfia_skill)
      duplicate = build(:user_sfia_skill, user: user, sfia_skill: sfia_skill)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:sfia_skill_id]).to include('has already been added')
    end
  end
end
