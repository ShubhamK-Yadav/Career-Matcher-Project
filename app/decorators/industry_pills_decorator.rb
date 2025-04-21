# frozen_string_literal: true

# Decorator for rendering industry pill on career and career type pages
class IndustryPillsDecorator < Draper::Decorator
  delegate_all

  def render_industry_pills(industries, limit: 6)
    h.content_tag(:div, class: 'd-flex flex-wrap align-items-center gap-1', 'aria-label': 'Industry tags') do
      if limit.zero?
        h.safe_join(industries.map { |industry| render_pill(industry.name) })
      else
        h.safe_join([render_first_n_pills(industries, limit), render_overflow_pill(industries, limit)].compact)
      end
    end
  end

  private

  def render_first_n_pills(industries, limit)
    industries.first(limit).map do |industry|
      render_pill(industry.name)
    end
  end

  def render_overflow_pill(industries, limit)
    return nil if industries.size <= limit

    remaining = industries[limit..]
    render_pill(nil, overflow: true, count: industries.size - limit,
                     remaining_industries: remaining.map(&:name).join(', '))
  end

  def render_pill(text, overflow: false, count: nil, remaining_industries: nil)
    h.render partial: 'shared/industry_pill',
             locals: {
               text: text,
               overflow: overflow,
               count: count,
               remaining_industries: remaining_industries
             }
  end
end
