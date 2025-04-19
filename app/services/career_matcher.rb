# frozen_string_literal: true

# Career Matcher Service to allow users to match with careers
class CareerMatcher
  MatchResult = Struct.new(:career, :match_percent, :missing_skills, :matched_skills, :underleveled_skills)

  def initialize(user)
    @user = user
    @user_skills = user.user_sfia_skills.index_by(&:sfia_skill_id)
  end

  def ranked_matches(min_percent: 0)
    careers = Career.includes(:career_sfia_skills, :sfia_skills)
    matches = careers.map { |career| calculate_match(career) }.compact
    matches.select { |match| match.match_percent >= min_percent }
           .sort_by { |match| -match.match_percent }
  end

  def calculate_match(career)
    return nil if career.nil? || career.career_sfia_skills.empty?

    required_skills = career.career_sfia_skills

    matched, missing, underleveled = categorize_skills(required_skills)
    match_percent = calculate_percentage(matched.size, required_skills.size)

    MatchResult.new(career, match_percent, missing, matched, underleveled)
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

  def calculate_percentage(matched_count, total_count)
    ((matched_count.to_f / total_count) * 100).round
  end
end
