# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CareerHopDistanceUpdateJob, type: :job do
  include DistanceHelpers

  let(:career_type_a) { create(:career_type, title: 'Software Engineering') }
  let(:career_type_b) { create(:career_type, title: 'DevOps') }
  let(:career_type_c) { create(:career_type, title: 'Data Science') }
  let(:career_type_d) { create(:career_type, title: 'Security') }

  let(:career_a) { create(:career, career_type: career_type_a, name: 'Software Engineer', level: 1) }
  let(:career_b) { create(:career, career_type: career_type_b, name: 'Senior Software Engineer', level: 2) }
  let(:career_c) { create(:career, career_type: career_type_c, name: 'Lead Software Engineer', level: 3) }
  let(:career_d) { create(:career, career_type: career_type_d, name: 'Principal Engineer', level: 4) }

  before do
    ActiveJob::Base.queue_adapter = :test
    CareerHopDistanceService.new.recalculate_all
  end

  describe '#perform' do
    context 'with successor relationships' do
      before do
        create(:career_promotion, career: career_a, successor: career_b)
        create(:career_promotion, career: career_b, successor: career_c)
        CareerHopDistanceService.new.recalculate_all
      end

      it 'updates hop distances after adding successor' do
        initial = hop_distances_for_careers([career_a, career_b, career_c])
        expect(initial).not_to be_empty

        create(:career_promotion, career: career_c, successor: career_d)

        described_class.perform_now(career_d)

        updated = hop_distances_for_careers([career_a, career_b, career_c, career_d])
        expect(updated).not_to eq(initial)
        expect(updated[[career_a.id, career_d.id].sort]).to eq(3)
        expect(updated[[career_b.id, career_d.id].sort]).to eq(2)
        expect(updated[[career_c.id, career_d.id].sort]).to eq(1)
      end

      it 'updates distances when adding a new start career' do
        initial = hop_distances_for_careers([career_a, career_b, career_c])
        expect(initial).not_to be_empty

        create(:career_promotion, career: career_d, successor: career_a)

        described_class.perform_now(career_d)

        updated = hop_distances_for_careers([career_a, career_b, career_c, career_d])
        expect(updated[[career_d.id, career_a.id].sort]).to eq(1)
        expect(updated[[career_d.id, career_b.id].sort]).to eq(2)
        expect(updated[[career_d.id, career_c.id].sort]).to eq(3)
      end
    end
  end
end
