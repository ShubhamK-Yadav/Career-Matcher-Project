# frozen_string_literal: true

# == Schema Information
#
# Table name: plans
#
#  id             :bigint           not null, primary key
#  cost_per_month :integer
#  discount       :integer
#  max_users      :integer
#  name           :string
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
require 'rails_helper'

RSpec.describe Plan, type: :model do # rubocop:disable Metrics/BlockLength
  before do
    @name = 'Test Plan Name'
  end

  after do
    Plan.delete_all
  end

  it 'create Plan' do
    @new_plan = Plan.create!(name: @name)
    expect(Plan.all.count).to_not eq 0

    saved = Plan.where(id: @new_plan.id).first
    expect(saved).to_not eq nil

    expect(saved.name).to eq @name
  end

  it 'edit Plan' do
    @new_plan = Plan.create!(name: @name)
    expect(Plan.all.count).to_not eq 0

    saved = Plan.where(id: @new_plan.id).first
    expect(saved.name).to eq @name

    new_name = 'Test New Plan name'
    @new_plan.name = new_name
    @new_plan.save

    new_saved = Plan.where(id: @new_plan.id).first
    expect(new_saved.name).to eq new_name
  end

  it 'delete Plan' do
    @new_plan = Plan.create!(name: @name)

    saved = Plan.where(id: @new_plan.id).first
    expect(saved).to_not eq nil
    saved.destroy
    saved = Plan.where(id: @new_plan.id).first
    expect(saved).to eq nil
  end
end
