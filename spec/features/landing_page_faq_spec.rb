# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'Submitting an FAQ question as a visitor' do # rubocop:disable Metrics/BlockLength
  specify 'I can access the FAQ page from the home page' do
    visit '/'
    within '.navbar', text: 'FAQ' do
      click_on 'FAQ'
    end

    expect(page).to have_content 'Add a Question'
  end
  specify 'After visiting the FAQ page, I can submit an FAQ question' do
    visit '/'
    within '.navbar', text: 'FAQ' do
      click_on 'FAQ'
    end

    expect(page).to have_content 'Add a Question'

    click_on 'Add a Question'

    fill_in 'Your Question', with: 'MyContent'
    fill_in 'Your Email', with: 'MyEmail@gmail.com'
    click_on 'Submit Question'

    expect(page).to have_content 'Your question has been submitted!'
  end
  specify 'I cannot see the button to Submit Answer' do
    visit '/'
    within '.navbar', text: 'FAQ' do
      click_on 'FAQ'
    end

    click_on 'Add a Question'

    fill_in 'Your Question', with: 'MyContent'
    fill_in 'Your Email', with: 'MyEmail@gmail.com'
    click_on 'Submit Question'

    visit questions_path
    within(:css, 'li') do
      expect(page).to_not have_button 'Submit Answer'
    end
  end
end

RSpec.feature 'Submit responses as the product owner' do # rubocop:disable Metrics/BlockLength
  specify 'After visiting the FAQ page, I can submit a question' do
    visit '/'
    within '.navbar', text: 'FAQ' do
      click_on 'FAQ'
    end

    login_as FactoryBot.create(:user, role: 2)

    click_on 'Add a Question'

    fill_in 'Your Question', with: 'MyContent'
    fill_in 'Your Email', with: 'MyEmail@gmail.com'
    click_on 'Submit Question'

    expect(page).to have_content 'Your question has been submitted!'

    within(:css, 'li') do
      expect(page).to have_content 'MyContent'
      expect(page).to have_button 'Submit Answer'
    end
  end

  specify 'After visiting the FAQ page, I can submit responses to questions' do
    visit '/'
    within '.navbar', text: 'FAQ' do
      click_on 'FAQ'
    end

    login_as FactoryBot.create(:user, role: 2)

    click_on 'Add a Question'
    fill_in 'Your Question', with: 'Test Content'
    fill_in 'Your Email', with: 'Test Email'
    click_on 'Submit Question'

    within(:css, 'li') do
      fill_in 'Write your answer here...', with: 'TestAnswer'
      click_on 'Submit Answer'
    end

    expect(page).to have_content 'Answer added successfully'
  end
end
