# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CareerDecorator do
  let(:career) { create(:career, salary_lower: 30_000, salary_upper: 50_000) }
  let(:decorated_career) { career.decorate }

  describe '#salary_combined' do
    context 'when both salary_lower and salary_upper are present' do
      it 'returns the combined salary range formatted as currency' do
        expect(decorated_career.salary_combined).to eq('£30,000 - £50,000')
      end
    end

    context 'when either salary_lower or salary_upper is nil' do
      before do
        career.salary_lower = nil
        career.salary_upper = nil
      end

      it 'returns "Not specified"' do
        expect(decorated_career.salary_combined).to eq('Not Specified')
      end
    end
  end
end
