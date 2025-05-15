# frozen_string_literal: true

# == Schema Information
#
# Table name: tool_and_techniques
#
#  id          :bigint           not null, primary key
#  category    :string
#  description :text
#  name        :string
#  url         :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
class ToolAndTechnique < ApplicationRecord
  has_and_belongs_to_many :career_types
end
