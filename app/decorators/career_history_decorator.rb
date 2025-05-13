# frozen_string_literal: true

# Decorator for CareerHistory
class CareerHistoryDecorator < ApplicationDecorator
  delegate_all

  def formatted_changed_at
    object.changed_at.strftime('%d %B, %Y %H:%M')
  end
end
