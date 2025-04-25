# Jobs Helper
module JobsHelper
    def viewing_own_job?(user, job)
      user_signed_in? && (user.product_owner?||user.reporter?)
    end
  end
  