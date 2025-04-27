# frozen_string_literal: true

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
class Certificate < ApplicationRecord
end
