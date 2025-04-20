# == Schema Information
#
# Table name: certificates
#
#  id            :bigint           not null, primary key
#  category      :string
#  description   :text
#  external_link :string
#  guide         :text
#  name          :string
#  related_areas :text
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#
require 'rails_helper'

RSpec.describe Certificate, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
