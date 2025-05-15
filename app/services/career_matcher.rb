# frozen_string_literal: true

# Career Matcher Service to allow users to match with careers
class CareerMatcher
  MatchResult = Struct.new(:career, :match_percent, :missing_skills, :matched_skills, :underleveled_skills,
                           :matched_qualifications, :missing_qualifications, :at_least_one)

  def initialize(user, skills = nil)
    @user = user
    @user_skills = skills || user.user_sfia_skills.index_by(&:sfia_skill_id)
    @user_qualifications = user.user_qualifications.index_by(&:qualification_id)
  end

  def ranked_matches(min_percent: 0)
    careers = Career.includes(:career_sfia_skills, :sfia_skills, :career_qualifications, :qualifications)
    matches = careers.map { |career| calculate_match(career) }.compact
    matches.select { |match| match.match_percent >= min_percent }
           .sort_by { |match| -match.match_percent }
  end

  def at_least_one_matches
    careers = Career.includes(:career_sfia_skills, :sfia_skills, :career_qualifications, :qualifications)
    matches = careers.map { |career| calculate_match(career) }.compact
    filtered = matches.select(&:at_least_one)
    filtered.sort_by { |match| -match.match_percent }
  end

  def calculate_match(career)
    return nil if career.nil? || career.career_sfia_skills.empty?

    required_skills = career.career_sfia_skills
    required_qualifications = career.career_qualifications

    matched_skills, missing_skills, underleveled_skills = categorize_skills(required_skills)
    matched_quals, missing_quals = categorize_qualifications(required_qualifications)

    match_percent = calculate_percentage(matched_skills.size, required_skills.size)
    at_least_one = matched_skills.any?

    MatchResult.new(career.decorate, match_percent, missing_skills, matched_skills, underleveled_skills,
                   matched_quals, missing_quals, at_least_one)
  end

  def categorize_skills(required_skills)
    required_skills.each_with_object([[], [], []]) do |req, result|
      categorize_skill(req, result)
    end
  end

  def categorize_skill(req, (matched, missing, underleveled))
    user_skill = @user_skills[req.sfia_skill_id]

    if user_skill.nil?
      missing << req
    elsif user_skill.sfia_level >= req.sfia_level
      matched << req
    else
      underleveled << req
    end
  end

  def categorize_qualifications(required_qualifications)
    required_qualifications.each_with_object([[], []]) do |req, (matched, missing)|
      user_qual = @user_qualifications[req.qualification_id]

      if user_qual.nil?
        missing << req if req.highly_recommended
      elsif req.min_grade.nil? || user_qual.grade >= req.min_grade
        matched << req
      else
        missing << req if req.highly_recommended
      end
    end
  end

  def calculate_percentage(matched_count, total_count)
    ((matched_count.to_f / total_count) * 100).round
  end
end
