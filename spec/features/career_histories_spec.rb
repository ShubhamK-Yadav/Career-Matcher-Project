# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the career history page' do
  context 'As a non logged in user' do
    specify 'I cannot access the career history page' do
      visit '/career_histories'

      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end

  context 'As a normal user' do
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:software_developer_type) { FactoryBot.create(:software_developer_type) }
    let!(:research_scientist_type) { FactoryBot.create(:research_scientist_type) }
    let!(:devops_engineer_type) { FactoryBot.create(:devops_engineer_type) }
    let!(:career) { FactoryBot.create(:career, career_type: software_developer_type) }
    let!(:mid_level_career) { FactoryBot.create(:mid_level_career, career_type: software_developer_type) }
    let!(:senior_career) { FactoryBot.create(:senior_career, career_type: software_developer_type) }
    let!(:researcher) { FactoryBot.create(:researcher, career_type: research_scientist_type) }
    let!(:devops_career) { FactoryBot.create(:mid_level_devops, career_type: devops_engineer_type) }

    before do
      login_as normal_user
    end

    specify 'I can access the career history page' do
      visit '/'
      within '.navbar', text: normal_user.email do
        click_on 'Profile'
      end
      click_on 'Career History'

      expect(page).to have_content 'Career History'
    end

    specify 'I can add a current career and see it on career history' do
      visit '/profile'

      click_on 'Edit Profile'
      select career.name, from: 'Current Career'
      click_button 'Update Profile'

      visit '/career_histories'

      expect(page).to have_content career.name
    end

    specify 'I can add multiple current careers and see it on career history' do
      visit '/profile'

      click_on 'Edit Profile'
      select career.name, from: 'Current Career'
      click_button 'Update Profile'

      click_on 'Edit Profile'
      select mid_level_career.name, from: 'Current Career'
      click_button 'Update Profile'

      visit '/career_histories'

      expect(page.body.index(mid_level_career.name)).to be < page.body.index(career.name)
    end

    specify 'I can add multiple current careers, then remove it and see it career history' do
      visit '/profile'

      click_on 'Edit Profile'
      select career.name, from: 'Current Career'
      click_button 'Update Profile'

      click_on 'Edit Profile'
      select mid_level_career.name, from: 'Current Career'
      click_button 'Update Profile'

      click_on 'Edit Profile'
      select '', from: 'Current Career'
      click_button 'Update Profile'

      visit '/career_histories'

      expect(page.body.index(mid_level_career.name)).to be < page.body.index(career.name)
    end
  end
end
