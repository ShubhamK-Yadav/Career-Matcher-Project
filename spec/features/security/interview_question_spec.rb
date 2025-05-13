# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interview questions authentication' do
  let!(:interview_question1) { FactoryBot.create(:interview_question) }
  let!(:interview_question2) do
    FactoryBot.create(:interview_question, content: 'Q2', answer: 'A2')
  end
  after do
    InterviewQuestion.delete_all
  end

  specify 'I cannot access interview questions pages without logging in' do
    visit interview_questions_path

    expect(page).not_to have_content('Click on the field you want to get practice on:')

    visit "interview_questions/start?field=#{interview_question1.field}"

    expect(page).not_to have_button('Show Example Answer')
    expect(page).not_to have_button('Hide Example Answer')
  end
end
