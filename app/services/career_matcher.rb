class CareerMatcher
    MatchResult = Struct.new(:career, :match_percent, :missing_skills, :matched_skills)

    def initialize(user)
        @user = user
        @user_skills = user.user_sfia_skills.index_by(&:sfia_skill_id)
    end

    def ranked_matches(min_percent: 0)
        Career.includes(:career_sfia_skills, :sfia_skills).map do |career|
          calculate_match(career)
        end.compact.select { |match| match.match_percent >= min_percent }
          .sort_by { |match| -match.match_percent }
      end
    
    private

    def calculate_match(career)
        required_skills = career.career_sfia_skills
        return nil if required_skills.empty?
    
        matched = []
        missing = []
    
        required_skills.each do |req|
          user_skill = @user_skills[req.sfia_skill_id]
          if user_skill && user_skill.sfia_level >= req.sfia_level
            matched << req
          else
            missing << req
          end
        end
    
        match_percent = ((matched.size.to_f / required_skills.size) * 100).round
        MatchResult.new(career, match_percent, missing, matched)
      end
end