# frozen_string_literal: true

# == Schema Information
#
# Table name: reviews
#
#  id         :bigint           not null, primary key
#  archived   :boolean
#  content    :text
#  dislikes   :integer
#  likes      :integer
#  name       :string
#  stars      :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
require 'rails_helper'

RSpec.describe Review, type: :model do # rubocop:disable Metrics/BlockLength
  before do
    @content = 'Test Review Content'
  end

  after do
    Review.delete_all
  end

  it 'create Review' do
    @new_review = Review.create!(content: @content)
    expect(Review.all.count).to_not eq 0

    saved = Review.where(id: @new_review.id).first
    expect(saved).to_not eq nil

    expect(saved.content).to eq @content
  end

  it 'edit Review' do
    @new_review = Review.create!(content: @content)
    expect(Review.all.count).to_not eq 0

    saved = Review.where(id: @new_review.id).first
    expect(saved.content).to eq @content

    new_content = 'Test New Review Content'
    @new_review.content = new_content
    @new_review.save

    new_saved = Review.where(id: @new_review.id).first
    expect(new_saved.content).to eq new_content
  end

  it 'delete Review' do
    @new_review = Review.create!(content: @content)

    saved = Review.where(id: @new_review.id).first
    expect(saved).to_not eq nil
    saved.destroy
    saved = Review.where(id: @new_review.id).first
    expect(saved).to eq nil
  end
end
