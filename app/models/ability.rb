# frozen_string_literal: true

# The class to use with cancancan gem
class Ability
  include CanCan::Ability
  def initialize(user) # rubocop:disable Metrics/MethodLength, Metrics/AbcSize
    user ||= User.new

    can %i[read new create like dislike star], Question, archived: false
    can %i[read], Answer
    can %i[read new create like dislike], Review, archived: false
    can %i[new create], Interest
    can :share, :feature

    if user.normal?
      can %i[read search match what_if_match], Career
      can %i[read search], Industry
      can %i[read create destroy], Bookmark, user: user
      can %i[read], InterviewQuestion
      can %i[read create], MockInterview, user: user
      can %i[create], MockReply
      can %i[read update], :profile
      can [:read], Job
      can [:career_skills], User
      if user.current_career&.career_type
        can %i[read user_tools], ToolAndTechnique, career_types: user.current_career&.career_type
      else 
        can %i[read user_tools], ToolAndTechnique
      end

    end

    if user.reporter?
      can [:read], Plan
      can :index, :report
    end

    return unless user.product_owner?

    can [:read], Interest
    can [:manage], Question
    can [:manage], Answer
    can [:manage], Review
    can [:manage], Plan
    can [:manage], User

    can [:manage], Career
    can [:manage], Industry
    can [:manage], CareerPromotion
    can [:manage], CareerAdjacency
    can [:manage], InterviewQuestion
    can [:manage], CareerType
    can [:manage], SfiaSkill
    can [:manage], Job
    can %i[read update], :profile
    can [:manage], MockInterview
    can [:manage], MockReply
    can [:manage], InterviewQuestion
    can [:manage], Certificate
    can [:manage], PracticeProject
    can [:manage], ToolAndTechnique
  end
end
