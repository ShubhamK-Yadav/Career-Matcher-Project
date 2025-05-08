# frozen_string_literal: true

require 'rails_helper'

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

