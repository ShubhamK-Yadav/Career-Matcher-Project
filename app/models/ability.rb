# frozen_string_literal: true

# The class to use with cancancan gem
class Ability
  include CanCan::Ability
  def initialize(user)
    user ||= User.new

    can [:read], User if user.reporter?

    return unless user.product_owner?

    can [:manage], User
  end
end
