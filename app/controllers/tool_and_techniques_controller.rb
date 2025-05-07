# frozen_string_literal: true

# Tool And Techniques Controller
class ToolAndTechniquesController < ApplicationController
  before_action :set_tool, only: %i[show edit update destroy]
  before_action :set_user
  authorize_resource

  def index
    @tools = ToolAndTechnique.includes(:career_types)
  end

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

  private

  def set_tool
    @tool = ToolAndTechnique.find(params[:id])
  end

  def set_user
    @user = current_user
  end

  def tool_params
    params.require(:tool_and_technique).permit(:name, :description, :url, :category, career_type_ids: [])
  end
end
