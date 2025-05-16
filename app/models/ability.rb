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
      can %i[read], SfiaSkill
      can %i[read search match potential_career_match graph], Career
      can %i[read search], Industry
      can %i[read create destroy], Bookmark, user: user
      can %i[read], InterviewQuestion
      can %i[read search], Certificate
      can %i[read search], PracticeProject
      can %i[read create], MockInterview, user: user
      can %i[create], MockReply
      can %i[read update], :profile
      can [:read], PracticeProject
      can [:read], Job
      can %i[career_skills career_histories], User
      can :read, CareerHistory, user_id: user.id
      can %i[read user_tools], ToolAndTechnique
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
    can [:manage], Qualification
    can [:manage], Job
    can %i[read update career_histories], :profile
    can [:manage], MockInterview
    can [:manage], MockReply
    can [:manage], InterviewQuestion
    can [:manage], Certificate
    can [:manage], PracticeProject
    can [:manage], ToolAndTechnique
  end
end
