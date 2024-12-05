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

RSpec.describe Feature, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
