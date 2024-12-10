# frozen_string_literal: true

# == Schema Information
#
# Table name: features
#
#  id          :bigint           not null, primary key
#  description :string
#  name        :string
#  shares      :integer          default(0)
#  visits      :integer          default(0)
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
require 'rails_helper'

RSpec.describe Feature, type: :model do # rubocop:disable Metrics/BlockLength
  before do
    @name = 'Test Feature Name'
  end

  after do
    Feature.delete_all
  end

  it 'create Feature' do
    @new_feature = Feature.create!(name: @name)
    expect(Feature.all.count).to_not eq 0

    saved = Feature.where(id: @new_feature.id).first
    expect(saved).to_not eq nil

    expect(saved.name).to eq @name
  end

  it 'edit Feature' do
    @new_feature = Feature.create!(name: @name)
    expect(Feature.all.count).to_not eq 0

    saved = Feature.where(id: @new_feature.id).first
    expect(saved.name).to eq @name

    new_name = 'Test New Feature Name'
    @new_feature.name = new_name
    @new_feature.save

    new_saved = Feature.where(id: @new_feature.id).first
    expect(new_saved.name).to eq new_name
  end

  it 'delete Feature' do
    @new_feature = Feature.create!(name: @name)

    saved = Feature.where(id: @new_feature.id).first
    expect(saved).to_not eq nil
    saved.destroy
    saved = Feature.where(id: @new_feature.id).first
    expect(saved).to eq nil
  end
end
