# frozen_string_literal: true

# Tool And Techniques Controller
class ToolAndTechniquesController < ApplicationController
  before_action :set_tool, only: %i[show edit update destroy]
  before_action :set_your_tools, only: %i[index user_tools]
  before_action :set_page_title
  authorize_resource

  def index; end

  def show; end

  def edit; end

  def search
    @tools = ToolAndTechnique.all
    if params[:search][:name].present?
      @tools = @tools.where('name ILIKE ?',
                            "%#{ToolAndTechnique.sanitize_sql_like(params[:search][:name])}%")
    end
    @tools = @tools.page(params[:page]).per_page(10).decorate
    render :index
  end

  def new
    @tool = ToolAndTechnique.new
  end

  def create
    @tool = ToolAndTechnique.new(tool_params)

    if @tool.save
      redirect_to tool_and_techniques_path, notice: 'Tool was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @tool.update(tool_params)
      redirect_to tool_and_techniques_path, notice: 'Tool was successfully updated.', status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @tool.destroy
    redirect_to tool_and_techniques_path, notice: 'Tool was successfully destroyed.', status: :see_other
  end

  def user_tools
    # puts @tools.to_sql
  end

  private

  def set_page_title
    @page_title = 'Tool and Techniques'
  end

  def set_tool
    @tool = ToolAndTechnique.find(params[:id])
  end

  def set_your_tools # rubocop:disable Metrics/AbcSize
    if current_user.product_owner?
      @tools = ToolAndTechnique.includes(:career_types).distinct.page(params[:page]).per_page(15)
    elsif current_user.career&.career_type
      @tools = ToolAndTechnique.includes(:career_types)
                               .where(career_types: { id: current_user.career&.career_type_id })
                               .distinct.page(params[:page]).per_page(15)
    end
  end

  def tool_params
    params.require(:tool_and_technique).permit(:name, :description, :url, :category, career_type_ids: [])
  end
end
