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
class Feature < ApplicationRecord
  has_and_belongs_to_many :plans

  def self.all_ordered
    Feature.all.order('id ASC')
  end
end
