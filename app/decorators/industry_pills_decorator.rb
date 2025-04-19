class IndustryPillsDecorator < Draper::Decorator
  delegate_all
  
  def render_industry_pills(industries, limit: 6)
    h.content_tag(:div, class: 'd-flex flex-wrap align-items-center gap-1', 'aria-label': 'Industry tags') do
      h.safe_join([
        render_first_n_pills(industries, limit),
        render_overflow_pill(industries, limit)
      ].compact)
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
    h.content_tag(:span,
      "+#{industries.size - limit}",
      class: 'badge rounded-pill border border-secondary text-secondary px-2 py-0 mb-1 small',
      title: remaining.map(&:name).join(", "),
      'aria-label': "And #{industries.size - limit} more industries: #{remaining.map(&:name).join(", ")}"
    )
  end

  def render_pill(text)
    h.content_tag(:span, text,
      class: 'badge rounded-pill border border-secondary text-secondary px-2 py-0 me-1 mb-1 small',
      'aria-label': "Industry: #{text}"
    )
  end
end 