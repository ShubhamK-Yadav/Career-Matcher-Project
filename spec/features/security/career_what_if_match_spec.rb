# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the career potential_career_match page' do
  context 'As a non logged in user' do
    specify 'I cannot access the what if match page' do
      visit '/careers/potential_career_match'

      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end
end
