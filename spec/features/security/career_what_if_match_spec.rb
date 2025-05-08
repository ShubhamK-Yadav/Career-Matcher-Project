# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the career what if match page' do
  context 'As a non logged in user' do
    specify 'I cannot access the what if match page' do
      visit '/careers/what_if_match'

      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end
end

