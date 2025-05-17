# frozen_string_literal: true

# Portfolio Controller
class PortfoliosController < ApplicationController
  before_action :set_page_title
  def introduction; end

  def professional; end

  def industry_specific; end

  def index; end

  private

  def set_page_title
    @page_title = 'Portofolio'
  end
end
