# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'Choosing a plan' do # rubocop:disable Metrics/BlockLength
  let!(:plan1) { FactoryBot.create(:plan, :plan1, features: [FactoryBot.create(:feature, name: 'Feature 1')]) }
  let!(:plan2) do
    FactoryBot.create(:plan, :plan2, features: [FactoryBot.create(:feature, name: 'Feature 1'),
                                                FactoryBot.create(:feature, name: 'Feature 2')])
  end

  specify 'I can access the plans page' do
    visit '/'
    click_on 'Pricing'
    p plan1.discount
    p plan2.discount
    expect(page).to have_content 'Pricing'
  end

  specify 'I view all plans' do
    visit '/'
    click_on 'Pricing'

    expect(Plan.all.count).not_to eq 0
  end

  specify 'I can view type of accepted payments' do
    visit '/'
    click_on 'Pricing'
    expect(page).to have_content 'We accept the following types of payments:'
    expect(page).to have_css("img[alt='Visa']")
    expect(page).to have_css("img[alt='Mastercard']")
    expect(page).to have_css("img[alt='Paypal']")
    expect(page).to have_css("img[alt='GPay']")
    expect(page).to have_css("img[alt='ApplePay']")
  end

  specify 'I can view all features in Plans' do
    visit '/'
    click_on 'Pricing'

    plan2.features.each do |feature|
      expect(page).to have_content feature.name
    end
  end
  specify 'I can view all discounts and prices in Plans' do
    visit '/'
    click_on 'Pricing'
    discounted_price = plan1.cost_per_month - (plan1.cost_per_month * plan1.discount / 100.0)

    Plan.all.each do |plan|
      expect(page).to have_content plan.cost_per_month
      if plan.discount_positive?
        expect(page).to have_content("-#{plan.discount} %")
        expect(page).to have_content("£#{discounted_price} / month")
      end
    end
  end
end
