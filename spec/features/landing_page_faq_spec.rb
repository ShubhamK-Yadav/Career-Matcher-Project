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
  specify 'After visiting the FAQ page, the FAQ can not be attacked by XSS' do
    visit '/'
    within '.navbar', text: 'FAQ' do
      click_on 'FAQ'
    end

    expected_current_host = current_host

    expect(page).to have_content 'Add a Question'

    click_on 'Add a Question'

    fill_in 'Your Question', with: "<h1>MyContent</h1>
                                <script>
                                  (function() {
                                    window.location.replace('http://api.rubyonrails.org/classes/ActionView/Helpers/SanitizeHelper.html');
                                  })();
                                </script>"

    fill_in 'Your Email', with: 'MyEmail@gmail.com'
    click_on 'Submit Question'
    expect(current_host).to eq expected_current_host
    expect(page).to have_content 'Your question has been submitted!'
    expect(page).to have_content 'MyContent'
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
  specify 'After visiting the FAQ page, the response can not be attacked by XSS' do
    visit '/'
    within '.navbar', text: 'FAQ' do
      click_on 'FAQ'
    end

    expected_current_host = current_host

    login_as FactoryBot.create(:user, role: 2)

    click_on 'Add a Question'
    fill_in 'Your Question', with: 'Test Content'
    fill_in 'Your Email', with: 'Test Email'
    click_on 'Submit Question'

    within(:css, 'li') do
      fill_in 'Write your answer here...', with: "<h1>TestAnswer</h1>
                                <script>
                                  (function() {
                                    window.location.replace('http://api.rubyonrails.org/classes/ActionView/Helpers/SanitizeHelper.html');
                                  })();
                                </script>"
      click_on 'Submit Answer'
    end
    expect(page).to have_content 'Answer added successfully'
    expect(current_host).to eq expected_current_host
    expect(page).to have_content 'TestAnswer'
  end
end
