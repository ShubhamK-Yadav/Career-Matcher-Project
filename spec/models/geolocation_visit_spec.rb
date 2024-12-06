# frozen_string_literal: true

# == Schema Information
#
# Table name: geolocation_visits
#
#  id         :bigint           not null, primary key
#  country    :string
#  visits     :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
require 'rails_helper'

RSpec.describe GeolocationVisit, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
