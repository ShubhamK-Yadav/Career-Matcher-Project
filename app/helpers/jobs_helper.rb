# frozen_string_literal: true

# Jobs Helper
module JobsHelper
  def viewing_own_job?(user, _job)
    user_signed_in? && (user.product_owner? || user.reporter?)
  end
end
