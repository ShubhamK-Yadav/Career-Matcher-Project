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

    let!(:mast_qualifications) { create(:masters_degree) }
    let!(:bach_qualifications) { create(:bachelors_honours_degree) }
    let!(:a_level_qualifications) { create(:a_level) }

    before do
      login_as normal_user
    end

    specify 'I can access the career page' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      expect(page).to have_content 'Listing Careers'
    end

    specify 'I can view all current careers' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end
      expect(page).to have_content career.name.to_s
      expect(page).to have_content mid_level_career.name.to_s
      expect(page).to have_content senior_career.name.to_s
      expect(page).to have_content researcher.name.to_s
      expect(page).to have_content devops_career.name.to_s
    end

    specify 'I can search by career name' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      fill_in 'Name', with: career.name
      click_on 'Search'

      expect(page).to have_content career.name.to_s
      expect(page).to_not have_content mid_level_career.name.to_s
      expect(page).to_not have_content senior_career.name.to_s
      expect(page).to_not have_content researcher.name.to_s
      expect(page).to_not have_content devops_career.name.to_s
    end

    specify 'I can search by partial career name' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      fill_in 'Name', with: career.name[0..2]
      click_on 'Search'

      expect(page).to have_content career.name.to_s
      expect(page).to_not have_content mid_level_career.name.to_s
      expect(page).to_not have_content senior_career.name.to_s
      expect(page).to_not have_content researcher.name.to_s
      expect(page).to_not have_content devops_career.name.to_s
    end

    specify 'I can search by salary' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      fill_in 'Min salary', with: ((mid_level_career.salary_lower + mid_level_career.salary_upper) / 2)
      click_on 'Search'

      expect(page).to_not have_content career.name.to_s
      expect(page).to have_content mid_level_career.name.to_s
      expect(page).to_not have_content senior_career.name.to_s
      expect(page).to_not have_content researcher.name.to_s
      expect(page).to have_content devops_career.name.to_s
    end

    specify 'I can filter by industry' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      select 'Education', from: 'Industry'
      click_on 'Search'

      expect(page).to have_content career.name.to_s
      expect(page).to have_content mid_level_career.name.to_s
      expect(page).to have_content senior_career.name.to_s
      expect(page).to have_content researcher.name.to_s
      expect(page).to_not have_content devops_career.name.to_s
    end

    specify 'I can filter careers by salary range' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      # Enter salary range
      fill_in 'Min salary', with: mid_level_career.salary_lower
      fill_in 'Max salary', with: mid_level_career.salary_lower

      click_on 'Search'

      expect(page).to have_content mid_level_career.name.to_s
      expect(page).to_not have_content senior_career.name.to_s
    end
    specify 'I can filter by Researcher industry' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      select 'Research', from: 'Industry'
      click_on 'Search'

      expect(page).to have_content researcher.name.to_s
      expect(page).to_not have_content career.name.to_s
      expect(page).to_not have_content mid_level_career.name.to_s
      expect(page).to_not have_content senior_career.name.to_s
      expect(page).to_not have_content devops_career.name.to_s
    end

    specify 'I can see a specific career' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      within "#career_#{career.id}" do
        click_on 'Show'
      end

      expect(page).to have_content career.name.to_s
      expect(page).to have_content career.description.to_s
      career.industries.each do |industry|
        expect(page).to have_content industry.name.to_s
      end
      expect(page).to have_content 'Back'

      expect(page).to_not have_content mid_level_career.name.to_s
      expect(page).to_not have_content senior_career.name.to_s
      expect(page).to_not have_content researcher.name.to_s
      expect(page).to_not have_content devops_career.name.to_s
    end

    specify 'I can see a specific career successor' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      within "#career_#{career_with_successor.id}" do
        click_on 'Show'
      end

      expect(page).to have_content career_with_successor.name.to_s
      expect(page).to have_content career_with_successor.description.to_s
      career_with_successor.industries.each do |industry|
        expect(page).to have_content industry.name.to_s
      end
      expect(page).to have_content career_with_successor.successors[0].name.to_s
    end

    specify 'I can see a specific career predecessor' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      successor = career_with_successor.successors[0]

      within "#career_#{successor.id}" do
        click_on 'Show'
      end

      expect(page).to have_content successor.name.to_s
      expect(page).to have_content successor.description.to_s
      successor.industries.each do |industry|
        expect(page).to have_content industry.name.to_s
      end
      expect(page).to have_content career_with_successor.name.to_s
    end

    specify 'I can see adjacent careers' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      within "#career_#{devops_career.id}" do
        click_on 'Show'
      end

      expect(page).to have_content devops_career.name.to_s
      expect(page).to have_content devops_career.description.to_s
      devops_career.industries.each do |industry|
        expect(page).to have_content industry.name.to_s
      end

      career_adjacency.adjacent
      # Gets first mid level career of career type
      adjacent_match = Career.where(career_type: career_adjacency.career_type).where(level: 2).first
      expect(page).to have_content adjacent_match.name.to_s
    end

    specify 'I can see a specific career adjacent' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end
      expect(page).to have_content mid_level_career.name.to_s
    end

    specify 'I can not see Edit or Destroy button' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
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
        click_on 'Search Careers'
      end

      visit "/careers/#{career.id}/edit"

      expect(page).to have_content 'You are not authorized to access this page.'
    end

    specify 'I can sort careers by salary descendingly' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      click_on 'Salary'

      expect(page.body.index(senior_career.name)).to be < page.body.index(mid_level_career.name)
      expect(page.body.index(mid_level_career.name)).to be < page.body.index(career.name)
    end

    specify 'I can sort careers by salary ascendingly' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      click_on 'Salary'
      click_on 'Salary'

      expect(page.body.index(career.name)).to be < page.body.index(mid_level_career.name)
      expect(page.body.index(mid_level_career.name)).to be < page.body.index(senior_career.name)
    end

    specify 'I can sort careers by name ascendingly' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      click_on 'Name'

      expect(page.body.index(career.name)).to be < page.body.index(mid_level_career.name)
      expect(page.body.index(mid_level_career.name)).to be < page.body.index(senior_career.name)
    end

    specify 'I can sort careers by name descendingly' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      click_on 'Name'
      click_on 'Name'

      expect(page.body.index(senior_career.name)).to be < page.body.index(mid_level_career.name)
      expect(page.body.index(mid_level_career.name)).to be < page.body.index(career.name)
    end

    specify 'I can bookmark a career' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      within "#career_#{career.id}" do
        click_on 'Show'
      end

      click_on 'Bookmark Career'

      expect(page).to have_content 'Career bookmarked.'
      expect(page).to have_content 'Remove Bookmark'
    end

    specify 'I can view a career bookmark' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      within "#career_#{career.id}" do
        click_on 'Show'
      end

      click_on 'Bookmark Career'

      visit '/bookmarks'

      expect(page).to have_content career.name
    end

    specify 'I can remove a career bookmark' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      within "#career_#{career.id}" do
        click_on 'Show'
      end

      click_on 'Bookmark Career'

      click_on 'Remove Bookmark'

      expect(page).to have_content 'Career bookmarked destroyed.'
      expect(page).to have_content 'Bookmark Career'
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

    specify 'I can sort careers by number of jobs descendingly' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      click_on 'N of Jobs'

      expect(page.body.index(career.name)).to be < page.body.index(mid_level_career.name)
      expect(page.body.index(mid_level_career.name)).to be < page.body.index(senior_career.name)
    end

    specify 'I can sort careers by number of jobs ascendingly' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      click_on 'N of Jobs'
      click_on 'N of Jobs'

      expect(page.body.index(senior_career.name)).to be < page.body.index(mid_level_career.name)
      expect(page.body.index(mid_level_career.name)).to be < page.body.index(career.name)
    end
  end

  context 'As a product owner' do
    let!(:product_owner) { FactoryBot.create(:owner) }
    let!(:software_developer_type) { FactoryBot.create(:software_developer_type) }
    let!(:research_scientist_type) { FactoryBot.create(:research_scientist_type) }
    let!(:devops_engineer_type) { FactoryBot.create(:devops_engineer_type) }
    let!(:department_manager_type) { FactoryBot.create(:department_manager_type) }
    let!(:career) { FactoryBot.create(:career, career_type: software_developer_type) }
    let!(:mid_level_career) { FactoryBot.create(:mid_level_career, career_type: software_developer_type) }
    let!(:senior_career) { FactoryBot.create(:senior_career, career_type: software_developer_type) }
    let!(:career_adjacency) do
      FactoryBot.create(:devops_software_engineer_adjacency, career_type: software_developer_type,
                                                             adjacent: department_manager_type)
    end
    let!(:sfia_skill) { FactoryBot.create(:sfia_skill, title: 'Programming') }

    let!(:mast_qualifications) { create(:masters_degree) }
    let!(:bach_qualifications) { create(:bachelors_honours_degree) }
    let!(:a_level_qualifications) { create(:a_level) }

    before do
      login_as product_owner
    end

    specify 'I can access the career page' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      expect(page).to have_content 'Listing Careers'
    end

    specify 'I can view the create a new Career page' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      click_on 'New Career'

      expect(page).to have_content 'New Career'
    end

    specify 'I can create a new Career ' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      click_on 'New Career'

      fill_in 'Name', with: 'A test career'
      fill_in 'Description', with: 'A test career you can\'t get'
      select 'Department Manager', from: 'Career type'
      fill_in 'Level', with: '1'
      fill_in 'Salary upper', with: '1337'
      fill_in 'Salary lower', with: '8'

      click_on 'Save'

      expect(page).to have_content 'A test career'
      expect(page).to have_content 'A test career you can\'t get'
      expect(page).to have_content '£8 - £1,337'
    end

    specify 'I can create a new Career' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      click_on 'New Career'

      fill_in 'Name', with: 'A test career'
      fill_in 'Description', with: 'A test career you can\'t get'
      select 'Department Manager', from: 'Career type'
      fill_in 'Level', with: '1'

      fill_in 'Salary upper', with: '1337'
      fill_in 'Salary lower', with: '8'

      click_on 'Save'

      expect(page).to have_content 'Career was successfully created.'
      expect(page).to have_content 'A test career'
      expect(page).to have_content 'A test career you can\'t get'
      expect(page).to have_content '£8 - £1,337'
    end

    specify 'I can create a new Career with sensible values' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      click_on 'New Career'

      click_on 'Save'

      expect(page).to have_content "Name can't be blank"
      expect(page).to have_content "Description can't be blank"

      fill_in 'Name', with: 'A test career'
      fill_in 'Description', with: 'A test career you can\'t get'
      select 'Department Manager', from: 'Career type'
      fill_in 'Level', with: '1'

      fill_in 'Salary upper', with: '5'
      fill_in 'Salary lower', with: '10'

      click_on 'Save'

      expect(page).to have_content 'Salary upper must be greater than or equal to the lower salary bound'

      fill_in 'Salary upper', with: '1337'
      fill_in 'Salary lower', with: '8'

      click_on 'Save'

      expect(page).to have_content 'Career was successfully created.'
      expect(page).to have_content 'A test career'
      expect(page).to have_content 'A test career you can\'t get'
      expect(page).to have_content '£8 - £1,337'
    end

    specify 'I can edit a Career' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      within "#career_#{career.id}" do
        click_on 'Edit'
      end

      fill_in 'Name', with: 'An edited test career'
      fill_in 'Description', with: 'An edited test career you can\'t get'
      select 'Research Scientist', from: 'Career type'
      fill_in 'Salary upper', with: '13370'
      fill_in 'Salary lower', with: '80'

      click_on 'Save'

      expect(page).to have_content 'Career was successfully updated.'
      expect(page).to have_content 'An edited test career'
      expect(page).to have_content 'An edited test career you can\'t get'
      expect(page).to have_content '£80 - £13,370'
    end

    specify 'I can add a Career Successor' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      within "#career_#{career.id}" do
        click_on 'Edit'
      end

      select mid_level_career.name.to_s, from: 'career_promotion_successor_id'

      click_on 'Add Successor'

      expect(page).to have_content 'Career successor was successfully added.'
      expect(page).to have_link mid_level_career.name.to_s
    end

    specify 'I can remove a Career Successor' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      within "#career_#{career.id}" do
        click_on 'Edit'
      end

      select mid_level_career.name.to_s, from: 'career_promotion_successor_id'

      click_on 'Add Successor'

      expect(page).to have_link mid_level_career.name.to_s

      click_on 'Edit'

      click_on 'Remove Successor'

      expect(page).to have_content 'Career successor was successfully destroyed.'
      expect(page).to_not have_link mid_level_career.name.to_s
    end

    specify 'I can edit a Career Skills', js: true do
      visit '/'

      find('button.dropdown-toggle', text: 'Career').click

      click_on 'Search Careers'

      within "#career_#{career.id}" do
        click_on 'Edit'
      end

      click_on 'Remove'

      click_on 'Save'

      expect(page).to have_content 'Career was successfully updated.'
      expect(page).to_not have_content sfia_skill.title.to_s
    end

    specify 'I can edit a Career Qualifications', js: true do
      visit '/'

      find('button.dropdown-toggle', text: 'Career').click

      click_on 'Search Careers'

      within "#career_#{career.id}" do
        click_on 'Edit'
      end

      within all('.nested-qualification').first do
        find('select[name*="qualification_id"]').select 'Master\'s Degree in Computer Science'
        find('select[name*="grade"]').select '2:1'
      end

      click_on 'Save'

      expect(page).to have_content "Master's Degree in Computer Science"
      expect(page).to have_content "Min Grade 2:1"
      

      click_on 'Edit'

      within '.nested-qualification' do
        click_on 'Remove'
      end

      click_on 'Save'

      expect(page).to have_content 'Career was successfully updated.'
      expect(page).to_not have_content 'Master\'s Degree in Computer Science (Min Grade 2:1)'
    end

    specify 'I can destroy a Career ' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Search Careers'
      end

      within "#career_#{career.id}" do
        click_on 'Destroy'
      end

      expect(page).to_not have_content career.name
      expect(page).to_not have_content career.description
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
