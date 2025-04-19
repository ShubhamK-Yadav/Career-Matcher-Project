# frozen_string_literal: true

# == Schema Information
#
# Table name: user_qualifications
#
#  id               :bigint           not null, primary key
#  grade            :integer
#  qualification_id :bigint           not null
#  user_id          :bigint           not null
#
# Indexes
#
#  index_user_qualifications_on_grade                         (grade)
#  index_user_qualifications_on_qualification_id              (qualification_id)
#  index_user_qualifications_on_user_id                       (user_id)
#  index_user_qualifications_on_user_id_and_qualification_id  (user_id,qualification_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (qualification_id => qualifications.id)
#  fk_rails_...  (user_id => users.id)
#
require 'rails_helper'

RSpec.describe UserQualification, type: :model do
  let(:user) { create(:user) }
  let(:qualification) { create(:qualification) }

  describe 'validations' do
    it 'is valid with valid attributes' do
      user_qualification = build(:user_qualification, user: user, qualification: qualification)
      expect(user_qualification).to be_valid
    end

    it 'is valid without grade' do
      user_qualification = build(:qualification_without_grade, user: user, qualification: qualification)
      expect(user_qualification).to be_valid
    end

    it 'is not valid with duplicate user and qualification combination' do
      create(:user_qualification, user: user, qualification: qualification)
      duplicate = build(:user_qualification, user: user, qualification: qualification)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:user_id]).to include('already has this qualification')
    end

    it 'is not valid with non-integer grade' do
      user_qualification = build(:user_qualification, user: user, qualification: qualification, grade: 'A')
      expect(user_qualification).not_to be_valid
      expect(user_qualification.errors[:grade]).to include('is not a number')
    end
  end

  describe 'associations' do
    it 'belongs to a user' do
      user_qualification = create(:user_qualification, user: user, qualification: qualification)
      expect(user_qualification.user).to eq(user)
    end

    it 'belongs to a qualification' do
      user_qualification = create(:user_qualification, user: user, qualification: qualification)
      expect(user_qualification.qualification).to eq(qualification)
    end
  end
end
