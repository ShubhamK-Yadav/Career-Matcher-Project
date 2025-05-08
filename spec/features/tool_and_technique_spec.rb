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
  end
end
