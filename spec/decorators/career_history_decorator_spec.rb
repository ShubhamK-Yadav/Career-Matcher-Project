# frozen_string_literal: true

require 'rails_helper'

def create_career_history(user, career, changed_at)
  CareerHistory.create!(user: user, career: career, changed_at: changed_at)
end

def create_user_and_career
  user = User.create!(email: 'test@example.com', password: 'password')
  career = Career.create!(name: 'Software Engineer', description: 'Develop software', level: 1, salary_lower: 50_000,
                          salary_upper: 70_000)
  [user, career]
end

RSpec.describe CareerHistoryDecorator do
  let!(:normal_user) { FactoryBot.create(:normal_user) }
  let!(:software_developer_type) { FactoryBot.create(:software_developer_type) }
  let!(:career) { FactoryBot.create(:career, career_type: software_developer_type) }
  let!(:changed_at) { Time.zone.parse('2025-05-05 10:00:00') }

  describe '#formatted_changed_at' do
    it 'returns the formatted changed_at date' do
      career_history = CareerHistory.create!(user: normal_user, career: career, changed_at: changed_at).decorate

      expect(career_history.formatted_changed_at).to eq('05 May, 2025 10:00')
    end
  end
end
