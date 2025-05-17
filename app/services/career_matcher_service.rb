# frozen_string_literal: true

# Career Matcher Service to allow users to match with careers
class CareerMatcherService
  MatchResult = Struct.new(:career, :match_percent, :missing_skills, :matched_skills, :underleveled_skills,
                           :matched_qualifications, :missing_qualifications, :at_least_one)

  def initialize(user, skills = nil, qualifications = nil)
    @user = user
    @user_skills = skills || user.user_sfia_skills.index_by(&:sfia_skill_id)
    @user_qualifications = qualifications || user.user_qualifications.index_by(&:qualification_id)
  end

  def ranked_matches(min_percent: 0) # rubocop:disable Metrics/MethodLength
    matches = Career.joins(:career_sfia_skills)
                    .select('careers.*, COUNT(career_sfia_skills.id) AS total_skills,' \
                            'SUM(CASE WHEN user_sfia_skills.sfia_level' \
                            '>= career_sfia_skills.sfia_level THEN 1 ELSE 0 END) AS matched_skills_count')
                    .joins('LEFT JOIN user_sfia_skills ON user_sfia_skills.sfia_skill_id ' \
                           "= career_sfia_skills.sfia_skill_id AND user_sfia_skills.user_id = #{@user.id}")
                    .group('careers.id')
                    .having('SUM(CASE WHEN user_sfia_skills.sfia_level >= ' \
                            'career_sfia_skills.sfia_level THEN 1 ELSE 0 END) / COUNT(career_sfia_skills.id)::float ' \
                            '* 100 >= ?', min_percent)
                    .order('matched_skills_count DESC')

    matches.map do |career|
      career = Career.includes(career_sfia_skills: :sfia_skill).find(career.id)
      calculate_match(career)
    end
  end

  def at_least_one_matches # rubocop:disable Metrics/MethodLength
    matches = Career.joins(:career_sfia_skills)
                    .select('careers.*, COUNT(career_sfia_skills.id) AS total_skills,' \
                            'SUM(CASE WHEN user_sfia_skills.sfia_level' \
                            '>= career_sfia_skills.sfia_level THEN 1 ELSE 0 END) AS matched_skills_count')
                    .joins('LEFT JOIN user_sfia_skills ON user_sfia_skills.sfia_skill_id ' \
                           "= career_sfia_skills.sfia_skill_id AND user_sfia_skills.user_id = #{@user.id}")
                    .group('careers.id')
                    .having('SUM(CASE WHEN (user_sfia_skills.sfia_level + 2) ' \
                            '>= career_sfia_skills.sfia_level THEN 1 ELSE 0 END) > 0')
                    .order('matched_skills_count DESC')

    matches.map do |career|
      career = Career.includes(career_sfia_skills: :sfia_skill).find(career.id)
      calculate_match(career)
    end
  end

  def calculate_match(career)
    return nil if career.nil? || career.career_sfia_skills.empty?

    required_skills = career.career_sfia_skills
    required_qualifications = career.career_qualifications

    matched_skills, missing_skills, underleveled_skills = categorize_skills(required_skills)
    matched_quals, missing_quals = categorize_qualifications(required_qualifications)
    match_percent = calculate_percentage(matched_skills.size, required_skills.size)
    at_least_one = matched_skills.any?

    MatchResult.new(career.decorate, match_percent, missing_skills, matched_skills, underleveled_skills, matched_quals,
                    missing_quals, at_least_one)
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
      elsif req.highly_recommended
        missing << req
      end
    end
  end

  def calculate_percentage(matched_count, total_count)
    ((matched_count.to_f / total_count) * 100).round
  end
end
