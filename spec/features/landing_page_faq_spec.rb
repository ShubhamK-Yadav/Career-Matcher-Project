# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'Submitting an FAQ query as a visitor' do
  specify 'I can access the FAQ page from the home page' do
    visit '/'
    within '.navbar', text: 'FAQ' do
      click_on 'FAQ'
    end

    expect(page).to have_content 'Add a Question'
  end

  specify 'After visiting the FAQ page, I can submit a FAQ question' do
    visit '/'
    within '.navbar', text: 'FAQ' do
      click_on 'FAQ'
    end

    expect(page).to have_content 'Add a Question'

    click_on 'Add a Question'

    fill_in 'Content', with: 'MyContent'
    fill_in 'Email', with: 'MyEmail@gmail.com'
    click_on 'Submit Question'

    expect(page).to have_content 'Your question has been submitted!'
  end
end
