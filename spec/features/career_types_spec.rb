require 'rails_helper'

RSpec.describe 'Interacting with the Career Types page' do
    let!(:product_owner) { FactoryBot.create(:owner) }
    let!(:healthcare_industry) { FactoryBot.create(:healthcare_industry) }
    let!(:software_developer_type) { FactoryBot.create(:software_developer_type) }
    let!(:research_scientist_type) { FactoryBot.create(:research_scientist_type) }
    let!(:department_manager_type) { FactoryBot.create(:department_manager_type) }
    let!(:career_adjacency) { FactoryBot.create(:devops_software_engineer_adjacency, career_type: software_developer_type, adjacent: department_manager_type) }
    before do
        login_as product_owner
    end

    specify 'I can access the Career Types page' do
        visit '/'
        within '.navbar', text: 'Career' do
            click_on 'Career'
        end

        click_on 'Career Types'

        expect(page).to have_content 'Career Types'
    end

    specify 'I can add a Career Adjacent' do
        visit '/'
        within '.navbar' do
            click_on 'Career Types'
        end

        within "#career_type_#{research_scientist_type.id}" do
            click_on 'Edit'
        end

        expect(page).to have_content 'No adjacent career types'
        select software_developer_type.title.to_s, from: 'career_type[adjacent_career_type_ids][]'

        click_on 'Update Career type'

        expect(page).to have_content 'Career type was successfully updated.'
        expect(page).to have_content "#{software_developer_type.title} Remove"
    end

    specify 'I can modify description for a Career Type' do
        visit '/'
        within '.navbar' do
            click_on 'Career Types'
        end

        within "#career_type_#{software_developer_type.id}" do
            click_on 'Edit'
        end

        fill_in 'career_type_description', with: 'Software Developers don\'t code'

        click_on 'Update Career type'

        expect(page).to have_content 'Career type was successfully updated.'
        expect(page).to have_content 'Software Developers don\'t code'

        within '.navbar' do
            click_on 'Career Types'
        end

        expect(page).to have_content 'Software Developers don\'t code'

    end

    specify 'I can modify title for a Career Type' do
        visit '/'
        within '.navbar' do
            click_on 'Career Types'
        end

        within "#career_type_#{software_developer_type.id}" do
            click_on 'Edit'
        end

        fill_in 'career_type_title', with: 'Software Person'

        click_on 'Update Career type'

        expect(page).to have_content 'Career type was successfully updated.'
        expect(page).to have_field('career_type_title', with: 'Software Person')

        within '.navbar' do
            click_on 'Career Types'
        end

        expect(page).to have_content 'Software Person'
    end

    specify "I can't leave title blank" do
        visit '/'
        within '.navbar' do
            click_on 'Career Types'
        end
        
        within "#career_type_#{software_developer_type.id}" do
            click_on 'Edit'
        end

        fill_in 'career_type_title', with: ''

        click_on 'Update Career type'

        expect(page).to have_content "Title can't be blank"
    end

    specify 'I can modify industries for a Career Type' do
        visit '/'
        within '.navbar' do
            click_on 'Career Types'
        end

        within "#career_type_#{software_developer_type.id}" do
            click_on 'Edit'
        end

        expect(page).to have_content 'Healthcare'  # Checks if checkbox exists
        check "career_type_industry_ids_#{healthcare_industry.id}"

        click_on 'Update Career type'

        expect(page).to have_content 'Career type was successfully updated.'

        # Check if the Healthcare industry is selected
        expect(page).to have_checked_field("career_type_industry_ids_#{healthcare_industry.id}")

    end 

    specify 'I can remove a Career Adjacent' do
        visit '/'
        within '.navbar' do
            click_on 'Career Types'
        end

        within "#career_type_#{software_developer_type.id}" do
            click_on 'Edit'
        end

        expect(page).to have_content "#{department_manager_type.title} Remove"

        click_on 'Remove'

        expect(page).to_not have_content "#{department_manager_type.title} Remove"
        expect(page).to have_content 'Career adjacent was successfully removed.'
    end

    specify 'I can destroy a Career Type' do
        visit '/'
        within '.navbar' do
            click_on 'Career Types'
        end

        within "#career_type_#{research_scientist_type.id}" do
            click_on 'Destroy'
        end

        expect(page).to_not have_content research_scientist_type.title
        expect(page).to have_content 'Career type was successfully destroyed.'
    end

    specify 'I can add a Career Type' do
        visit '/'
        within '.navbar' do
            click_on 'Career Types'
        end

        click_on 'New Career Type'
        
        fill_in 'career_type_title', with: 'Software Worker'
        fill_in 'career_type_description', with: 'Software Engineers write code'
        check "career_type_industry_ids_#{healthcare_industry.id}"
        select software_developer_type.title.to_s, from: 'career_type[adjacent_career_type_ids][]'

        click_on 'Create Career type'
        
        expect(page).to have_content 'Career type was successfully created.'

        expect(page).to have_content 'Software Worker'
        expect(page).to have_content 'Software Engineers write code'
    end
end


RSpec.describe 'Interacting with the Career Types page' do
  let(:user) { FactoryBot.create(:user) }
  let(:career_type) { FactoryBot.create(:career_type) }

  before do
    login_as user
  end

  specify 'I cannot access the Career Types page' do
    visit career_types_path

    expect(page).to have_content 'You are not authorized to access this page.'
  end

  specify 'I cannot access the New Career Type page' do
    visit new_career_type_path

    expect(page).to have_content 'You are not authorized to access this page.'
  end

  specify 'I cannot access the Edit Career Type page' do
    visit edit_career_type_path(career_type)

    expect(page).to have_content 'You are not authorized to access this page.'
  end
end