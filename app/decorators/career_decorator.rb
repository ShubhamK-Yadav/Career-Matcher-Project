# frozen_string_literal: true

# Career Decorator
class CareerDecorator < ApplicationDecorator
  delegate_all

  def salary_combined
    return 'Not Specified' if salary_lower.nil? || salary_upper.nil?

    "#{h.number_to_currency(object.salary_lower, unit: '£',
                                                 precision: 0)} - #{h.number_to_currency(object.salary_upper,
                                                                                         unit: '£', precision: 0)}"
  end
end
