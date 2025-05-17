# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'As any user' do
  let!(:interview_question1) { FactoryBot.create(:interview_question) }
  let!(:interview_question2) do
    FactoryBot.create(:interview_question, content: 'Q2', answer: 'A2')
  end
  let!(:normal_user) { FactoryBot.create(:normal_user) }

  before do
    login_as normal_user
  end


  specify 'I can access interview questions fields page' do
    visit '/'

    expect(InterviewQuestion.all.count).not_to eq 0

    click_on 'Training'
    click_on 'Interview Questions'


    expect(page).to have_content(InterviewQuestion.all_fields[0])
  end

  specify 'I can only view answers after clicking the show answer button' do
    visit '/'

    click_on 'Training'
    click_on 'Interview Questions'
    click_on 'Start'

    save_and_open_page

    expect(page).to_not have_content(interview_question1.answer)
    expect(page).to_not have_content interview_question2.answer

    click_on 'Show Example Answer'

    expect(page).to have_content(interview_question1.answer).or have_content interview_question2.answer
  end

  specify 'I can view the next question' do
    visit '/'

    click_on 'Training'
    click_on 'Interview Questions'
    click_on 'Start'
    click_on 'Show Example Answer'

    expect(page).to have_button 'Next Question'
    expect(page).to have_content(interview_question1.content).or have_content interview_question2.content
  end
end
