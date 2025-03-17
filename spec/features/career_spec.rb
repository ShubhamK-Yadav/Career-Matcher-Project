# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the career page' do # rubocop:disable Metrics/BlockLength
  context 'As a non logged in user' do
    specify 'I cannot access the career page' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end

  context 'As a normal user' do # rubocop:disable Metrics/BlockLength
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:industry) { FactoryBot.create(:industry, name: 'Software Engineering') }
    let!(:another_industry) { FactoryBot.create(:industry, name: 'Healthcare') }
    let!(:career) { FactoryBot.create(:career, industry: industry) }
    let!(:mid_level_career) { FactoryBot.create(:mid_level_career, industry: industry) }
    let!(:senior_career) { FactoryBot.create(:senior_career, industry: industry) }
    let!(:healthcare_career) { FactoryBot.create(:career, name: 'Healthcare Engineer', industry: another_industry) }

    before do
      login_as normal_user
    end

    specify 'I can access the career page' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      expect(page).to have_content 'Listing Careers'
    end

    specify 'I can view all current careers' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      expect(page).to have_content career.name.to_s
      expect(page).to have_content mid_level_career.name.to_s
      expect(page).to have_content senior_career.name.to_s
      expect(page).to have_content healthcare_career.name.to_s
    end

    specify 'I can search by career name' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      fill_in 'Name', with: career.name
      click_on 'Search'

      expect(page).to have_content career.name.to_s
      expect(page).to_not have_content mid_level_career.name.to_s
      expect(page).to_not have_content senior_career.name.to_s
      expect(page).to_not have_content healthcare_career.name.to_s
    end

    specify 'I can search by partial career name' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      fill_in 'Name', with: career.name[0..2]
      click_on 'Search'

      expect(page).to have_content career.name.to_s
      expect(page).to_not have_content mid_level_career.name.to_s
      expect(page).to_not have_content senior_career.name.to_s
      expect(page).to_not have_content healthcare_career.name.to_s
    end

    specify 'I can search by salary' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      fill_in 'Salary', with: ((mid_level_career.salary_lower + mid_level_career.salary_upper) / 2)
      click_on 'Search'

      expect(page).to_not have_content career.name.to_s
      expect(page).to have_content mid_level_career.name.to_s
      expect(page).to_not have_content senior_career.name.to_s
      expect(page).to_not have_content healthcare_career.name.to_s
    end

    specify 'I can filter by industry' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      select 'Software Engineering', from: 'Industry'
      click_on 'Search'

      expect(page).to have_content career.name.to_s
      expect(page).to have_content mid_level_career.name.to_s
      expect(page).to have_content senior_career.name.to_s
      expect(page).to_not have_content healthcare_career.name.to_s
    end

    specify 'I can filter by Healthcare industry' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      select 'Healthcare', from: 'Industry'
      click_on 'Search'

      expect(page).to have_content healthcare_career.name.to_s
      expect(page).to_not have_content career.name.to_s
      expect(page).to_not have_content mid_level_career.name.to_s
      expect(page).to_not have_content senior_career.name.to_s
    end

    specify 'I can see a specific career' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      within "#career_#{career.id}" do
        click_on 'Show'
      end

      expect(page).to have_content career.name.to_s
      expect(page).to have_content career.description.to_s
      expect(page).to have_content career.industry.name.to_s
      expect(page).to have_content 'Back'
      expect(page).to_not have_content mid_level_career.name.to_s
      expect(page).to_not have_content senior_career.name.to_s
    end

    specify 'I can not see Edit or Destroy button' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      within "#career_#{career.id}" do
        click_on 'Show'
      end

      expect(page).to_not have_content 'Edit'
      expect(page).to_not have_content 'Destroy'
    end

    specify 'I cannot go to an edit link' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      visit "/careers/#{career.id}/edit"

      expect(page).to have_content 'You are not authorized to access this page.'
    end
  end
end
