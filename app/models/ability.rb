# frozen_string_literal: true

# The class to use with cancancan gem
class Ability
  include CanCan::Ability
  def initialize(_user)
    can [:manage], User
  end
end
