# frozen_string_literal: true

# The Features Controller
class GuidesController < ApplicationController
  before_action :set_page_title
  def index; end

  private

  def set_page_title
    @page_title = 'Guides'
  end
end
