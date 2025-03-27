class SkillsController < ApplicationController
    before_action :authenticate_user!
    load_and_authorize_resource
  
    def index
      @skills = Skill.all
    end
  
    def new
      @skill = Skill.new
    end
  
    def create
      @skill = Skill.new(skill_params)
      if @skill.save
        redirect_to skills_path, notice: 'Skill was successfully created.'
      else
        render :new
      end
    end
  
    private
  
    def skill_params
      params.require(:skill).permit(:name)
    end
  end
  