# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the career page' do
  context 'As a non logged in user' do
    specify 'I cannot access the career page' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end

  context 'As a normal user' do
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:product_owner) { FactoryBot.create(:owner) }
    let!(:software_developer_type) { FactoryBot.create(:software_developer_type) }
    let!(:research_scientist_type) { FactoryBot.create(:research_scientist_type) }
    let!(:devops_engineer_type) { FactoryBot.create(:devops_engineer_type) }
    let!(:career) { FactoryBot.create(:career, career_type: software_developer_type) }
    let!(:mid_level_career) { FactoryBot.create(:mid_level_career, career_type: software_developer_type) }
    let!(:senior_career) { FactoryBot.create(:senior_career, career_type: software_developer_type) }
    let!(:researcher) { FactoryBot.create(:researcher, career_type: research_scientist_type) }
    let!(:career_with_successor) { FactoryBot.create(:career_with_successor, career_type: software_developer_type) }
    let!(:devops_career) { FactoryBot.create(:mid_level_devops, career_type: devops_engineer_type) }
    let!(:career_adjacency) do
      FactoryBot.create(:devops_software_engineer_adjacency, career_type: devops_engineer_type,
                                                             adjacent: software_developer_type)
    end
    let!(:industry) { FactoryBot.create(:industry, name: 'Tech') }
    let!(:junior_level_job1) do
      FactoryBot.create(:job, title: 'Jun Engineer 1', industry: industry, career: career,
                              career_type: software_developer_type)
    end
    let!(:junior_level_job2) do
      FactoryBot.create(:job, title: 'Jun Engineer 2', industry: industry, career: career,
                              career_type: software_developer_type)
    end
    let!(:junior_level_job3) do
      FactoryBot.create(:job, title: ' Jun Engineer 3', industry: industry, career: career,
                              career_type: software_developer_type)
    end
    let!(:mid_level_job1) do
      FactoryBot.create(:job, title: 'Mid Engineer 1', industry: industry, career: mid_level_career,
                              career_type: software_developer_type)
    end
    let!(:mid_level_job2) do
      FactoryBot.create(:job, title: 'Mid Engineer 2', industry: industry, career: mid_level_career,
                              career_type: software_developer_type)
    end
    let!(:senior_job) do
      FactoryBot.create(:job, title: 'Senior Engineer', industry: industry, career: senior_career,
                              career_type: software_developer_type)
    end

    before do
      login_as normal_user
    end

    specify 'I cannot go to an edit link' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      visit "/careers/#{career.id}/edit"

      expect(page).to have_content 'You are not authorized to access this page.'
    end

    specify 'I cannot see a removed career bookmark if removed through book mark page' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      within "#career_#{career.id}" do
        click_on 'Show'
      end

      click_on 'Bookmark Career'

      visit '/bookmarks'

      click_on 'Remove Bookmark'

      expect(page).to_not have_content career.name
    end

    specify 'I cannot see a another users bookmark' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      within "#career_#{career.id}" do
        click_on 'Show'
      end

      click_on 'Bookmark Career'

      login_as product_owner

      visit '/bookmarks'

      expect(page).to_not have_content career.name
    end
  end

  context 'As normal user I cannot use security vulnerability' do
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:software_developer_type) { FactoryBot.create(:software_developer_type) }
    let!(:career) { FactoryBot.create(:career, career_type: software_developer_type) }
    let!(:mid_level_career) { FactoryBot.create(:mid_level_career, career_type: software_developer_type) }
    before do
      login_as normal_user
    end

    specify 'I cannot do sql injection' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      fill_in 'Name', with: career.name.to_s
      click_on 'Search'

      expect(page).to have_content career.name.to_s
      expect(page).to_not have_content mid_level_career.name.to_s

      fill_in 'Name', with: "#{career.name}') OR '1'--"
      click_on 'Search'

      expect(page).to_not have_content career.name.to_s
      expect(page).to_not have_content mid_level_career.name.to_s
    end

    specify 'I cannot do xss scripting' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      expected_current_host = current_host

      fill_in 'Name', with: "<h1>MyContent</h1>
                                <script>
                                  (function() {
                                    window.location.replace('http://api.rubyonrails.org/classes/ActionView/Helpers/SanitizeHelper.html');
                                  })();
                                </script>"

      click_on 'Search'

      expect(current_host).to eq expected_current_host

      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end
      click_on 'Search'

      expect(current_host).to eq expected_current_host
    end
  end
end

