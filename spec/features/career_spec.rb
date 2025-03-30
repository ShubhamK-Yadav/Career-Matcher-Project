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
    let!(:technology_industry) { FactoryBot.create(:technology_industry) }
    let!(:researcher_industry) { FactoryBot.create(:researcher_industry) }
    let!(:software_developer_type) { FactoryBot.create(:software_developer_type) }
    let!(:research_scientist_type) { FactoryBot.create(:research_scientist_type) }
    let!(:career) { FactoryBot.create(:career) }
    let!(:mid_level_career) { FactoryBot.create(:mid_level_career) }
    let!(:senior_career) { FactoryBot.create(:senior_career) }
    let!(:researcher) { FactoryBot.create(:researcher) }
    let!(:tech_software_career) { FactoryBot.create(:tech_software_career) }
    let!(:research_data_science_career) { FactoryBot.create(:research_data_science_career) }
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
      expect(page).to have_content researcher.name.to_s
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
      expect(page).to_not have_content researcher.name.to_s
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
      expect(page).to_not have_content researcher.name.to_s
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
      expect(page).to_not have_content researcher.name.to_s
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
      expect(page).to_not have_content researcher.name.to_s
    end

    specify 'I can filter by Researcher industry' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      select 'Researcher', from: 'Industry'
      click_on 'Search'

      expect(page).to have_content researcher.name.to_s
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
      expect(page).to_not have_content researcher.name.to_s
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

    specify 'I can sort careers by salary ascendingly' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      click_on 'Salary'

      expect(page.body.index(career.name)).to be < page.body.index(mid_level_career.name)
      expect(page.body.index(mid_level_career.name)).to be < page.body.index(senior_career.name)
    end

    specify 'I can sort careers by salary descendingly' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      click_on 'Salary'
      click_on 'Salary'

      expect(page.body.index(senior_career.name)).to be < page.body.index(mid_level_career.name)
      expect(page.body.index(mid_level_career.name)).to be < page.body.index(career.name)
    end

    specify 'I can sort careers by name ascendingly' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      click_on 'Name'

      expect(page.body.index(career.name)).to be < page.body.index(mid_level_career.name)
      expect(page.body.index(mid_level_career.name)).to be < page.body.index(senior_career.name)
    end

    specify 'I can sort careers by name descendingly' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      click_on 'Name'
      click_on 'Name'

      expect(page.body.index(senior_career.name)).to be < page.body.index(mid_level_career.name)
      expect(page.body.index(mid_level_career.name)).to be < page.body.index(career.name)
    end
  end

  context 'As a product owner' do # rubocop:disable Metrics/BlockLength
    let!(:product_owner) { FactoryBot.create(:owner) }
    let!(:imagination_industry) { FactoryBot.create(:industry, name: 'Imagination') }

    before do
      login_as product_owner
    end

    specify 'I can access the career page' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      expect(page).to have_content 'Listing Careers'
    end

    specify 'I can view the create a new Career page' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      click_on 'New Career'

      expect(page).to have_content 'New Career'
    end

    specify 'I can create a new Career ' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      click_on 'New Career'

      fill_in 'Name', with: 'A test career'
      fill_in 'Description', with: 'A test career you can\'t get'
      select 'Imagination', from: 'Industry'
      fill_in 'Salary upper', with: '1337'
      fill_in 'Salary lower', with: '8'

      click_on 'Save'

      expect(page).to have_content 'A test career'
      expect(page).to have_content 'A test career you can\'t get'
      expect(page).to have_content '£8 - £1337'
    end

    specify 'I can create a new Career' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      click_on 'New Career'

      fill_in 'Name', with: 'A test career'
      fill_in 'Description', with: 'A test career you can\'t get'
      select 'Imagination', from: 'Industry'
      fill_in 'Salary upper', with: '1337'
      fill_in 'Salary lower', with: '8'

      click_on 'Save'

      expect(page).to have_content 'Career was successfully created.'
      expect(page).to have_content 'A test career'
      expect(page).to have_content 'A test career you can\'t get'
      expect(page).to have_content '£8 - £1337'
    end

    specify 'I can create a new Career with sensible values' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      click_on 'New Career'

      click_on 'Save'

      expect(page).to have_content "Name can't be blank"
      expect(page).to have_content "Description can't be blank"

      fill_in 'Name', with: 'A test career'
      fill_in 'Description', with: 'A test career you can\'t get'
      select 'Imagination', from: 'Industry'

      fill_in 'Salary upper', with: '5'
      fill_in 'Salary lower', with: '10'

      click_on 'Save'

      expect(page).to have_content 'Salary upper must be greater than 10'

      fill_in 'Salary upper', with: '1337'
      fill_in 'Salary lower', with: '8'

      click_on 'Save'

      expect(page).to have_content 'Career was successfully created.'
      expect(page).to have_content 'A test career'
      expect(page).to have_content 'A test career you can\'t get'
      expect(page).to have_content '£8 - £1337'
    end

    let!(:software_engineering_industry) { FactoryBot.create(:software_engineering_industry) }
    let!(:career) { FactoryBot.create(:career, industry: software_engineering_industry) }

    specify 'I can edit a Career ' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      within "#career_#{career.id}" do
        click_on 'Edit'
      end

      fill_in 'Name', with: 'An edited test career'
      fill_in 'Description', with: 'An edited test career you can\'t get'
      select 'Software Engineering', from: 'Industry'
      fill_in 'Salary upper', with: '13370'
      fill_in 'Salary lower', with: '80'

      click_on 'Save'

      expect(page).to have_content 'Career was successfully updated.'
      expect(page).to have_content 'An edited test career'
      expect(page).to have_content 'An edited test career you can\'t get'
      expect(page).to have_content '£80 - £13370'
    end

    specify 'I can destroy a Career ' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
      end

      within "#career_#{career.id}" do
        click_on 'Destroy'
      end

      expect(page).to_not have_content career.name
      expect(page).to_not have_content career.description
      expect(page).to_not have_content career.industry
    end
  end

  context 'As normal user I cannot use security vulnerability' do # rubocop:disable Metrics/BlockLength
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:software_engineering_industry) { FactoryBot.create(:software_engineering_industry) }
    let!(:career) { FactoryBot.create(:career, industry: software_engineering_industry) }
    let!(:mid_level_career) { FactoryBot.create(:mid_level_career, industry: software_engineering_industry) }

    before do
      login_as normal_user
    end

    specify 'I cannot do sql injection' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career'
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
        click_on 'Career'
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
        click_on 'Career'
      end
      click_on 'Search'

      expect(current_host).to eq expected_current_host
    end
  end
end
