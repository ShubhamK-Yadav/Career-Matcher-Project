# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the tools and technique page' do
  context 'As owner' do
    let!(:product_owner) { FactoryBot.create(:owner) }
    let!(:software_developer_type) { FactoryBot.create(:software_developer_type) }
    let!(:tool) { FactoryBot.create(:tool_and_technique, name: 'Git', career_types: [software_developer_type]) }
    let!(:technique) { FactoryBot.create(:tool_and_technique, name: 'Agile', career_types: [software_developer_type]) }

    before { login_as product_owner }

    specify 'I can view all tools and techniques' do
      visit_tool_and_technique_page

      expect(page).to have_content tool.name
      expect(page).to have_content technique.name
    end
    specify 'I can see edit and delete button' do
      visit_tool_and_technique_page

      expect(page).to have_content 'Edit'
      expect(page).to have_content 'Delete'
    end

    specify 'I can create a new tool' do
      create_new_tool('VS Code')
      expect(page).to have_content 'VS Code'
    end

    specify 'I can edit a tool' do
      visit edit_tool_and_technique_path(tool)
      fill_in 'Name', with: 'Updated Tool'
      click_on 'Save'
      expect(page).to have_content 'Tool was successfully updated.'
      expect(page).to have_content 'Updated Tool'
    end
    specify 'I can delete a tool' do
      visit_tool_and_technique_page

      within "#tool_and_technique_#{tool.id}" do
        click_on 'Delete'
      end
      expect(page).to have_content 'Tool was successfully destroyed.'
      expect(page).not_to have_content 'Git'
    end
  end
  context 'As user' do
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:software_developer_type) { FactoryBot.create(:software_developer_type) }
    let!(:research_scientist_type) { FactoryBot.create(:research_scientist_type) }
    let!(:career) { FactoryBot.create(:career, career_type: software_developer_type) }
    let!(:researcher) { FactoryBot.create(:researcher, career_type: research_scientist_type) }
    let!(:tool) { FactoryBot.create(:tool_and_technique, name: 'Git', career_types: [software_developer_type]) }
    let!(:technique) { FactoryBot.create(:tool_and_technique, name: 'Agile', career_types: [software_developer_type]) }
    let!(:tool_r) { FactoryBot.create(:tool_and_technique, name: 'Research', career_types: [research_scientist_type]) }
    let!(:technique_r) { FactoryBot.create(:tool_and_technique, name: 'R2', career_types: [research_scientist_type]) }
    before do
      login_as normal_user
    end
    specify 'displays message when current user career is not added' do
      normal_user.update!(current_career: nil)
      visit '/profile'
      click_on 'View tools'

      expect(page).to have_content 'You haven\'t added your current career. '
      expect(page).to have_content 'Add it in your profile to see relevant Tools and Techniques.'
    end
    specify 'I can view my relevant tools and techniques' do
      normal_user.update!(current_career: career)

      visit '/profile'
      click_on 'View tools'

      expect(page).to have_content 'Git'
      expect(page).to have_content 'Agile'

      expect(page).not_to have_content 'Research'
      expect(page).not_to have_content 'R2'
    end
    specify 'I can view my relevant tools and techniques' do
      normal_user.update!(current_career: researcher)

      visit '/profile'
      click_on 'View tools'

      expect(page).to have_content 'Research'
      expect(page).to have_content 'R2'

      expect(page).not_to have_content 'Git'
      expect(page).not_to have_content 'Agile'
    end
    specify 'I cannot view others relevant tools and techniques by editing link' do
      normal_user.update!(current_career: researcher)

      visit '/profile'
      click_on 'View tools'

      visit "tool_and_techniques/#{tool.id}"

      expect(page).to have_content 'Git'
    end
    specify 'I cannot see edit and delete button' do
      visit '/profile'
      click_on 'View tools'

      expect(page).not_to have_content 'Edit'
      expect(page).not_to have_content 'Delete'
    end
  end
end
