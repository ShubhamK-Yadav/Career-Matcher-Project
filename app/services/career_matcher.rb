class CareerMatcher
    def initialize(user)
        @user = user
        @user_skills = user.user_sfia_skills.index_by(&:sfia_skill_id)
    end

    # iterates through careers and finds careers with user skills match
    def matched_careers
        Career.includes(:career_sfia_skills).select do |career|
            matches_career?(career)
        end
    end
    
    private
    
    def matches_career?(career)
        career.career_sfia_skills.all? do |required|
            user_skills = @user_skills[required.sfia_skill_id]
            user_skills && user_skills.sfia_level >= required.sfia_level
        end
    end
end