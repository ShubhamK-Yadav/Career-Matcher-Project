# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Authorisation: ' do
  let!(:normal_user) { FactoryBot.create(:normal_user, role: 0, email: 'n@e.com') }
  let!(:reporter) { FactoryBot.create(:reporter, role: 1, email: 'r@e.com') }
  let!(:product_owner) { FactoryBot.create(:product_owner, role: 2, email: 'o@e.com') }

  after(:all) do
    User.delete_all
  end

  context 'When logged in as a normal user -' do
    specify 'Interacting with FAQ functionalities' do
      login_as :normal_user
      visit questions_path
      expect(page).to have_content 'Frequently Asked Questions'
    end
  end
end
