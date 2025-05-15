# frozen_string_literal: true

# Service to build node objects for the career graph
class CareerNodeBuilderService
  def initialize(career, hop_distance_map: {}, current_career_id: nil)
    @career = career
    @hop_distance_map = hop_distance_map
    @current_career_id = current_career_id
  end

  def build
    build_base.merge(
      hop_distance: @current_career_id ? @hop_distance_map[[@current_career_id, @career.id]] : nil,
      sfia_skills: extract_sfia_skills,
      qualifications: extract_qualifications
    )
  end

  def build_base
    {
      id: @career.id,
      name: @career.name,
      level: @career.level,
      career_type: @career.career_type.title,
      salary_lower: @career.salary_lower,
      salary_upper: @career.salary_upper,
      description: @career.description
    }
  end

  private

  def extract_sfia_skills
    @career.career_sfia_skills.map do |cs|
      {
        id: cs.sfia_skill.id,
        title: cs.sfia_skill.title,
        level: cs.sfia_level,
        link: cs.sfia_skill.link
        time_estimation_in_weeks: cs.sfia_skill.time_estimation_in_weeks
      }
    end
  end

  def extract_qualifications
    @career.career_qualifications.map do |cq|
      {
        id: cq.qualification.id,
        title: cq.qualification.title,
        prefix: cq.qualification.prefix,
        highly_recommended: cq.highly_recommended
      }
    end
  end
end
