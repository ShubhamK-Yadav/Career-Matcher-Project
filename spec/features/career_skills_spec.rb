# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the career skills page' do
  context 'As a non logged in user' do
    specify 'I cannot access the career_skills page' do
      visit '/career_skills'

      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end

  context 'As a normal user' do
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:software_developer_type) { FactoryBot.create(:software_developer_type) }
    let!(:career) { FactoryBot.create(:career, career_type: software_developer_type, create_associations: true) }
    let!(:mid_level_career) do
      FactoryBot.create(:mid_level_career, career_type: software_developer_type, create_associations: true)
    end

    before do
      login_as normal_user
    end

    specify 'I can access the career_skills page' do
      visit '/career_skills'

      expect(page).to have_content 'Career Skills'
      expect(page).to have_content 'No current career chosen.'
      expect(page).to have_content 'No career goal chosen.'
    end

    specify 'I can set a current career and career goal' do
      visit '/profile'

      click_on 'Edit Profile'
      select career.name, from: 'Current Career'
      select mid_level_career.name, from: 'Career Goal'
      click_button 'Save Profile'

      visit '/career_skills'

      expect(page).to have_content 'Programming/Software Development (L2)'
      expect(page).to have_content 'Programming/Software Development (L2) Programming/Software Development (L3)'
    end
  end
end
