# frozen_string_literal: true

# A module for helper utilities related to users
module UserHelper
  def role_label(role)
    {
      'normal' => 'Normal',
      'reporter' => 'Reporter',
      'product_owner' => 'Product Owner'
    }[role.to_s] || role.to_s.titleize
  end
end
