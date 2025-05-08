# frozen_string_literal: true

# Tool And Techniques Controller
class ToolAndTechniquesController < ApplicationController
  before_action :set_tool, only: %i[show edit update destroy]
  before_action :set_your_tools, only: %i[index user_tools]
  authorize_resource

  def index; end

  def show; end

  def edit; end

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

  def user_tools; end

  private

  def set_tool
    @tool = ToolAndTechnique.find(params[:id])
  end

  def set_your_tools
    @tools = ToolAndTechnique.includes(:career_types).accessible_by(current_ability).distinct
  end

  def tool_params
    params.require(:tool_and_technique).permit(:name, :description, :url, :category, career_type_ids: [])
  end
end
