# frozen_string_literal: true

# The class to use with cancancan gem
class Ability
  include CanCan::Ability
  def initialize(user)
    user ||= User.new

    can %i[read new create like dislike star], Question
    can [:read], Answer
    can %i[read new create like dislike], Review, archived: false

    can [:read], User if user.reporter?

    return unless user.product_owner?

    can [:archive], Question
    can [:create], Answer
    can [:edit, :update], Answer
    can [:manage], Review
    can [:manage], User
  end
end
