# frozen_string_literal: true

# The a module to helper utilities for the application
module ApplicationHelper
  def no_record_tr(colspan, text = 'No records found')
    content_tag(:tr) do
      content_tag(:td, text, colspan: colspan, class: 'text-center')
    end
  end
end
