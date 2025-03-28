# frozen_string_literal: true

# == Schema Information
#
# Table name: career_types
#
#  id          :bigint           not null, primary key
#  description :text
#  title       :string
#
# Indexes
#
#  index_career_types_on_title  (title) UNIQUE
#
require 'rails_helper'

RSpec.describe CareerType, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
