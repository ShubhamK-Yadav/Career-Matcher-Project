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
end
