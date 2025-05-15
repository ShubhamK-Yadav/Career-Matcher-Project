# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the career what if match page' do
  context 'As a non logged in user' do
    specify 'I cannot access the what if match page' do
      visit '/careers/potential_career_match'

      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end

  context 'As a normal user' do
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:software_developer_type) { FactoryBot.create(:software_developer_type) }
    let!(:programming_skill) { FactoryBot.create(:programming_skill) }
    let!(:information_security_skill) { FactoryBot.create(:information_security_skill) }

    let!(:career) { FactoryBot.create(:career, career_type: software_developer_type) }
    let!(:mid_level_career) { FactoryBot.create(:mid_level_career, career_type: software_developer_type) }
    let!(:cybersecurity_career) { FactoryBot.create(:cybersecurity_career, career_type: software_developer_type) }

    let!(:career_sfia_skill) do
      FactoryBot.create(:career_sfia_skill, career: career, sfia_skill: programming_skill, sfia_level: 2)
    end
    let!(:mid_level_career_sfia_skill) do
      FactoryBot.create(:career_sfia_skill, career: mid_level_career, sfia_skill: programming_skill, sfia_level: 3)
    end
    let!(:cybersecurity_career_sfia_skill) do
      FactoryBot.create(:career_sfia_skill, career: cybersecurity_career, sfia_skill: information_security_skill,
                                            sfia_level: 2)
    end

    before do
      login_as normal_user
    end

    specify 'I can access the career what if page' do
      visit '/careers'

      click_on 'Potential Matches'

      expect(page).to have_content 'Skills Matched Careers if Your Skills Were Improved by 2 Levels'
      expect(page).to have_content 'You haven\'t added any SFIA skills yet. Add your skills in your profile to '
      expect(page).to have_content 'see relevant career matches.'
    end

    specify 'I can access the career_skills page' do
      visit '/profile'

      click_on 'Add Skills'

      within('.nested-skill') do
        select 'Programming/Software Development', from: 'Skill'

        select '1', from: 'Level'
      end

      click_on 'Update Skills'

      visit '/careers/potential_career_match'

      expect(page).to have_content career.name
      expect(page).to have_content mid_level_career.name
      expect(page).to_not have_content cybersecurity_career.name
    end
  end
end
