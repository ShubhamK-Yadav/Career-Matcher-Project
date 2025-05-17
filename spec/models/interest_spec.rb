# frozen_string_literal: true

# == Schema Information
#
# Table name: interests
#
#  id         :bigint           not null, primary key
#  country    :string
#  email      :string
#  journey    :string           is an Array
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  plan_id    :bigint           not null
#
# Indexes
#
#  index_interests_on_plan_id  (plan_id)
#
# Foreign Keys
#
#  fk_rails_...  (plan_id => plans.id)
#
require 'rails_helper'

RSpec.describe Interest, type: :model do
  before do
    @plan_name = 'Test Plan Name'
    @email = 'MyEmail@gmail.com'
    @new_plan = Plan.create!(name: @plan_name)

    @name = 'Name LastName'
  end

  after do
    Interest.delete_all
    Plan.delete_all
  end

  it 'create answer' do
    @new_interest = Interest.create!(name: @name, email: @email, plan: @new_plan)
    expect(Interest.all.count).to_not eq 0

    saved = Interest.where(id: @new_plan.id).first
    expect(saved).to_not eq nil

    expect(saved.name).to eq @name
  end

  it 'edit answer' do
    @new_interest = Interest.create!(name: @name, email: @email, plan: @new_plan)

    saved = Interest.where(id: @new_interest.id).first
    expect(saved.name).to eq @name

    new_name = 'NewName LastName'
    saved.name = new_name
    saved.save

    new_saved = Interest.where(id: @new_interest.id).first
    expect(new_saved.name).to eq new_name
  end

  it 'delete answer' do
    @new_interest = Interest.create!(name: @name, email: @email, plan: @new_plan)

    saved = Interest.where(id: @new_interest.id).first
    expect(saved).to_not eq nil
    saved.destroy

    saved = Interest.where(id: @new_interest.id).first
    expect(saved).to eq nil
  end
end
