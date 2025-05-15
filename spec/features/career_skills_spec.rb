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
    let!(:programming_skill) { FactoryBot.create(:programming_skill) }

    let!(:career) { FactoryBot.create(:career, career_type: software_developer_type) }
    let!(:mid_level_career) { FactoryBot.create(:mid_level_career, career_type: software_developer_type) }

    let!(:career_sfia_skill) do
      FactoryBot.create(:career_sfia_skill, career: career, sfia_skill: programming_skill, sfia_level: 2)
    end
    let!(:mid_level_career_sfia_skill) do
      FactoryBot.create(:career_sfia_skill, career: mid_level_career, sfia_skill: programming_skill, sfia_level: 3)
    end

    before do
      login_as normal_user
    end

    specify 'I can access the career_skills page' do
      visit '/career_skills'

      expect(page).to have_content 'Current Career Skill Breakdown'
      expect(page).to have_content 'No current career selected.'
      expect(page).to have_content 'No career goal selected.'
    end

    specify 'I can set a current career and career goal' do
      visit '/profile'

      click_on 'Edit Profile'

      select career.name, from: 'Current Career'
      select mid_level_career.name, from: 'Career Goal'

      click_button 'Update Profile'

      visit '/career_skills'

      expect(page).to have_content 'Programming/Software Development (L2)'
      expect(page).to have_content 'Programming/Software Development (L3)'
    end
  end
end
