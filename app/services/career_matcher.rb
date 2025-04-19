# frozen_string_literal: true

# Service Class to Match Users to Careers according to their skills
class CareerMatcher
  MatchResult = Struct.new(:career, :match_percent, :missing_skills, :matched_skills)

  def initialize(user)
    @user = user
    @user_skills = user.user_sfia_skills.index_by(&:sfia_skill_id)
  end

  def ranked_matches(min_percent: 0)
    careers = Career.includes(:career_sfia_skills, :sfia_skills)
    matches = careers.map { |career| calculate_match(career) }.compact
    filtered = matches.select { |match| match.match_percent >= min_percent }
    filtered.sort_by { |match| -match.match_percent }
  end

  private

  def calculate_match(career)
    required_skills = career.career_sfia_skills
    return nil if required_skills.empty?

    matched, missing = categorize_skills(required_skills)
    match_percent = calculate_percentage(matched.size, required_skills.size)

    MatchResult.new(career, match_percent, missing, matched)
  end

  def categorize_skills(required_skills) # rubocop:disable Metrics/MethodLength
    matched = []
    missing = []

    required_skills.each do |req|
      user_skill = @user_skills[req.sfia_skill_id]
      if skill_match?(user_skill, req)
        matched << req
      else
        missing << req
      end
    end

    [matched, missing]
  end

  def skill_match?(user_skill, required_skill)
    user_skill && user_skill.sfia_level >= required_skill.sfia_level
  end

  def calculate_percentage(matched_count, total_count)
    ((matched_count.to_f / total_count) * 100).round
  end
end
