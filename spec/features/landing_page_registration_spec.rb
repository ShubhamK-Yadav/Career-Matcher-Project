# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting registration as a user -' do
  context 'As a user' do
    specify 'I can register my interest' do
      visit '/'
    end
  end
end
