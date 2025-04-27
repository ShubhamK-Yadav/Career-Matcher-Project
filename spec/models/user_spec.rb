# frozen_string_literal: true

# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  bio                    :text
#  current_sign_in_at     :datetime
#  current_sign_in_ip     :string
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  failed_attempts        :integer          default(0), not null
#  last_sign_in_at        :datetime
#  last_sign_in_ip        :string
#  location               :string
#  locked_at              :datetime
#  name                   :string
#  remember_created_at    :datetime
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  role                   :integer          default("normal")
#  sign_in_count          :integer          default(0), not null
#  unlock_token           :string
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  career_goal_id         :bigint
#  current_career_id      :bigint
#
# Indexes
#
#  index_users_on_career_goal_id        (career_goal_id)
#  index_users_on_current_career_id     (current_career_id)
#  index_users_on_email                 (email) UNIQUE
#  index_users_on_reset_password_token  (reset_password_token) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (career_goal_id => careers.id)
#  fk_rails_...  (current_career_id => careers.id)
#
require 'rails_helper'

RSpec.describe User, type: :model do
  before do
    @email = '123@email.com'
    @password = '!GenesysPassword1234'
  end

  after do
    User.delete_all
  end

  it 'create user' do
    @new_user = User.create!(email: @email, password: @password)
    expect(User.all.count).to_not eq 0

    saved_user = User.where(id: @new_user.id).first
    expect(saved_user).to_not eq nil

    expect(saved_user.email).to eq @email
  end

  it 'rejects create user if password is too simple' do
    @new_user = User.create(email: @email, password: '12345678')
    expect(User.all.count).to eq 0
  end

  it 'edit user' do
    @new_user = User.create!(email: @email, password: @password)
    expect(User.all.count).to_not eq 0

    saved_user = User.where(id: @new_user.id).first
    expect(saved_user.email).to eq @email

    new_email = '321@email.com'
    @new_user.email = new_email
    @new_user.save

    new_saved_user = User.where(id: @new_user.id).first
    expect(new_saved_user.email).to eq new_email
  end

  it 'delete user' do
    @new_user = User.create!(email: @email, password: @password)

    saved_user = User.where(id: @new_user.id).first
    expect(saved_user).to_not eq nil
    saved_user.destroy
    saved_user = User.where(id: @new_user.id).first
    expect(saved_user).to eq nil
  end

  it 'has default role as normal' do
    @new_user = User.create!(email: @email, password: @password)
    expect(@new_user.role).to eq 'normal'
  end

  it 'validates role values' do
    @new_user = User.create!(email: @email, password: @password)
    expect { @new_user.role = 'invalid_role' }.to raise_error(ArgumentError)
  end

  it 'can update bio and location' do
    @new_user = User.create!(email: @email, password: @password)
    bio = 'Software developer with 5 years of experience'
    location = 'New York, USA'

    @new_user.update!(bio: bio, location: location)
    saved_user = User.find(@new_user.id)

    expect(saved_user.bio).to eq bio
    expect(saved_user.location).to eq location
  end

  it 'tracks sign in information' do
    @new_user = User.create!(email: @email, password: @password)
    expect(@new_user.sign_in_count).to eq 0

    # Simulate a sign in
    @new_user.update!(
      sign_in_count: 1,
      current_sign_in_at: Time.current,
      last_sign_in_at: Time.current,
      current_sign_in_ip: '127.0.0.1',
      last_sign_in_ip: '127.0.0.1'
    )

    saved_user = User.find(@new_user.id)
    expect(saved_user.sign_in_count).to eq 1
    expect(saved_user.current_sign_in_ip).to eq '127.0.0.1'
  end

  it 'handles password reset functionality' do
    @new_user = User.create!(email: @email, password: @password)
    reset_token = 'reset_token_123'
    reset_sent_at = Time.current

    @new_user.update!(
      reset_password_token: reset_token,
      reset_password_sent_at: reset_sent_at
    )

    saved_user = User.find(@new_user.id)
    expect(saved_user.reset_password_token).to eq reset_token
    expect(saved_user.reset_password_sent_at).to be_within(1.second).of(reset_sent_at)
  end

  it 'validates email format' do
    invalid_user = User.new(email: 'invalid-email', password: @password)
    expect(invalid_user.valid?).to be false
    expect(invalid_user.errors[:email]).to include('must be a valid email address')
  end

  it 'validates email uniqueness' do
    User.create!(email: @email, password: @password)
    duplicate_user = User.new(email: @email, password: @password)
    expect(duplicate_user.valid?).to be false
    expect(duplicate_user.errors[:email]).to include('has already been taken')
  end

  describe 'associations' do
    let(:user) { User.create!(email: @email, password: @password) }
    let(:career) do
      Career.create!(name: 'Software Engineer', description: 'Test', level: 1, salary_lower: 50_000,
                     salary_upper: 100_000, career_type: CareerType.create!(title: 'Engineering'))
    end
    let(:sfia_skill) { SfiaSkill.create!(title: 'Programming', acronym: 'PROG') }
    let(:qualification) do
      Qualification.create!(title: 'BSc Computer Science', prefix: 'BSc', education_level: 1, grade_format: 1)
    end

    after(:each) do
      UserQualification.destroy_all
      UserSfiaSkill.destroy_all
      Bookmark.destroy_all
      MockInterview.destroy_all
      Career.destroy_all
      CareerType.destroy_all
      SfiaSkill.destroy_all
      Qualification.destroy_all
    end

    it 'can have SFIA skills' do
      user_sfia_skill = user.user_sfia_skills.create!(sfia_skill: sfia_skill, sfia_level: 3)
      expect(user.sfia_skills).to include(sfia_skill)
      expect(user.user_sfia_skills).to include(user_sfia_skill)
    end

    it 'can have qualifications' do
      user_qualification = user.user_qualifications.create!(qualification: qualification, grade: 1)
      expect(user.qualifications).to include(qualification)
      expect(user.user_qualifications).to include(user_qualification)
    end

    it 'can have bookmarks' do
      bookmark = user.bookmarks.create!(career: career)
      expect(user.bookmarks).to include(bookmark)
      expect(user.bookmarked_careers).to include(career)
    end

    it 'can have mock interviews' do
      mock_interview = user.mock_interviews.create!(question: 'Tell me about yourself')
      expect(user.mock_interviews).to include(mock_interview)
    end

    describe 'destruction dependencies' do
      it 'destroys user_sfia_skills when user is destroyed' do
        user_sfia_skill = user.user_sfia_skills.create!(sfia_skill: sfia_skill, sfia_level: 3)
        user.destroy
        expect(UserSfiaSkill.exists?(user_sfia_skill.id)).to be false
      end

      it 'destroys bookmarks when user is destroyed' do
        bookmark = user.bookmarks.create!(career: career)
        user.destroy
        expect(Bookmark.exists?(bookmark.id)).to be false
      end

      it 'destroys user_qualifications when user is destroyed' do
        user_qualification = user.user_qualifications.create!(qualification: qualification, grade: 1)
        user.destroy
        expect(UserQualification.exists?(user_qualification.id)).to be false
      end

      it 'destroys mock_interviews when user is destroyed' do
        mock_interview = user.mock_interviews.create!(question: 'Tell me about yourself')
        user.destroy
        expect(MockInterview.exists?(mock_interview.id)).to be false
      end
    end
  end
end
