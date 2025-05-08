# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the career page' do
  context 'As a non logged in user' do
    specify 'I cannot access the career page' do
      visit '/'
      within '.navbar' do
        click_on 'Introduction to Portfolio'
      end

      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end
end

