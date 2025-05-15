# frozen_string_literal: true

# spec/support/industry_helpers.rb

module IndustryHelpers
  def visit_tool_and_technique_page
    visit '/'
    within '.navbar', text: 'Tools' do
      click_on 'Tools'
    end
  end

  def create_new_tool(name)
    visit_tool_and_technique_page
    click_on 'New Tool'
    fill_in 'Name', with: name
    click_on 'Create'
  end
end
