# app/controllers/jobs_controller.rb
class JobsController < ApplicationController
    before_action :set_job, only: %i[show edit update destroy]
    authorize_resource
  
    def index
        @jobs = Job.includes(:industry, :career_type).all
      
        if params[:search].present?
          if params[:search][:title].present?
            title = Job.sanitize_sql_like(params[:search][:title])
            @jobs = @jobs.where("jobs.title ILIKE ?", "%#{title}%")
          end
      
          if params[:search][:industry_id].present?
            @jobs = @jobs.where(industry_id: params[:search][:industry_id])
          end
      
          if params[:search][:career_type_id].present?
            @jobs = @jobs.where(career_type_id: params[:search][:career_type_id])
          end
        end
      
        @jobs = @jobs.order(:title).paginate(page: params[:page], per_page: 15)
    end
  
    def show; end
  
    def new
      @job = Job.new
      load_associations
    end
  
    def edit
      load_associations
    end
  
    def create
      @job = Job.new(job_params)
  
      if @job.save
        redirect_to @job, notice: 'Job was successfully created.'
      else
        load_associations
        render :new, status: :unprocessable_entity
      end
    end
  
    def update
      if @job.update(job_params)
        redirect_to @job, notice: 'Job was successfully updated.', status: :see_other
      else
        load_associations
        render :edit, status: :unprocessable_entity
      end
    end

    def edit_skills
      @sfia_skills = SfiaSkill.order(:title)
      @sfia_levels = (1..7).map { |level| [ "Level #{level}", level ] }
      @job.job_sfia_skills.build if @job.job_sfia_skills.empty?
    end

    def update_skills
      if @job.update(job_skills_params)
        redirect_to job_path, notice: 'Skills updated successfully!'
      else
        @sfia_skills = SfiaSkill.order(:title)
        @sfia_levels = (1..7).map { |level| [ "Level #{level}", level ] }
        render :edit, status: :unprocessable_entity
      end
    end
  
    def destroy
      @job.destroy
      redirect_to jobs_path, notice: 'Job was successfully deleted.', status: :see_other
    end
  
    private
  
    def set_job
      @job = Job.find(params[:id])
    end
  
    def load_associations
      @industries = Industry.order(:name)
      @career_types = CareerType.order(:title)
      @sfia_skills = SfiaSkill.order(:title)
      @sfia_levels = (1..7).map { |level| ["Level #{level}", level] }
    
      @job.job_sfia_skills.build if @job.job_sfia_skills.empty?
    end
  
    def job_params
      params.require(:job).permit(
        :title,
        :description,
        :industry_id,
        :career_type_id,
        job_sfia_skills_attributes: [:id, :sfia_skill_id, :sfia_level, :_destroy]
      )
    end

    def job_skills_params
      params.require(:job).permit(job_sfia_skills_attributes: [:id, :sfia_skill_id, :sfia_level, :_destroy])
    end
  end
  