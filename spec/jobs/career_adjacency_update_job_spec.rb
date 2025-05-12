# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CareerAdjacencyUpdateJob, type: :job do
  include DistanceHelpers

  let(:software_engineering_type) { create(:career_type, title: 'Software Engineering') }
  let(:devops_type) { create(:career_type, title: 'DevOps') }
  let(:data_science_type) { create(:career_type, title: 'Data Science') }
  let(:security_type) { create(:career_type, title: 'Security') }

  let(:software_engineer) do
    create(:career, career_type: software_engineering_type, name: 'Software Engineer', level: 1)
  end
  let(:senior_software_engineer) do
    create(:career, career_type: devops_type, name: 'Senior DevOps Engineer', level: 1)
  end
  let(:lead_software_engineer) do
    create(:career, career_type: data_science_type, name: 'Lead Data Scientist', level: 1)
  end
  let(:principal_engineer) do
    create(:career, career_type: security_type, name: 'Security Principal Engineer', level: 1)
  end

  before do
    ActiveJob::Base.queue_adapter = :test
    CareerHopDistanceService.new.recalculate_all
  end

  describe '#perform' do
    context 'with adjacent relationships' do
      let(:devops_engineer) { create(:career, career_type: devops_type, name: 'DevOps Engineer', level: 1) }
      let(:data_engineer) { create(:career, career_type: data_science_type, name: 'Data Engineer', level: 1) }

      before do
        # Set up adjacent relationships between careers at the same level
        create(:career_adjacency, career_type: software_engineer.career_type, adjacent: devops_engineer.career_type)
        create(:career_adjacency, career_type: data_engineer.career_type, adjacent: principal_engineer.career_type)
        CareerHopDistanceService.new(debug: true).recalculate_all
      end

      it 'updates distances for adjacent careers' do
        # First calculate initial distances
        initial = hop_distances_for_careers([software_engineer, devops_engineer, data_engineer, principal_engineer])
        expect(initial).not_to be_empty

        puts "\nInitial hop distances:"
        initial.each do |(id1, id2), distance|
          puts "#{Career.find(id1).name} -> #{Career.find(id2).name}: #{distance}"
        end

        # Add a new adjacency to trigger updates
        create(:career_adjacency, career_type: software_engineering_type, adjacent: data_science_type)
        described_class.perform_now(software_engineering_type.id)

        updated = hop_distances_for_careers([software_engineer, devops_engineer, data_engineer, principal_engineer])
        puts "\nUpdated hop distances:"
        updated.each do |(id1, id2), distance|
          puts "#{Career.find(id1).name} -> #{Career.find(id2).name}: #{distance}"
        end

        expect(updated).not_to eq(initial)
        expect(updated[[software_engineer.id, devops_engineer.id].sort]).to eq(1) # Same level (1)
        expect(updated[[data_engineer.id, principal_engineer.id].sort]).to eq(1) # Same level (1)
      end

      it 'updates distances when removing an adjacency' do
        # First calculate initial distances
        initial = hop_distances_for_careers([software_engineer, devops_engineer, data_engineer, principal_engineer])
        expect(initial[[software_engineer.id, devops_engineer.id].sort]).to eq(1)

        # Add a new adjacency first to ensure we have changes
        create(:career_adjacency, career_type: software_engineering_type, adjacent: data_science_type)
        CareerHopDistanceService.new.recalculate_all

        # Then remove the original adjacency
        CareerAdjacency.where(career_type: software_engineering_type, adjacent: devops_type).destroy_all
        described_class.perform_now(software_engineering_type.id)

        updated = hop_distances_for_careers([software_engineer, devops_engineer, data_engineer, principal_engineer])

        expect(updated).not_to eq(initial)
        expect(updated[[software_engineer.id, devops_engineer.id].sort]).to be_nil # No longer adjacent
      end
    end

    context 'with both successor and adjacent relationships' do
      let(:senior_devops_engineer) { create(:career, career_type: devops_type, name: 'DevOps Engineer', level: 3) }

      before do
        create(:career_promotion, career: software_engineer, successor: senior_software_engineer)
        create(:career_promotion, career: senior_software_engineer, successor: lead_software_engineer)
        create(:career_adjacency, career_type: lead_software_engineer.career_type,
                                  adjacent: senior_devops_engineer.career_type)
        CareerHopDistanceService.new.recalculate_all
      end

      it 'computes combined distances correctly' do
        # First calculate initial distances
        initial = hop_distances_for_careers([software_engineer, senior_software_engineer, lead_software_engineer,
                                             senior_devops_engineer])
        puts "\nInitial hop distances:"
        initial.each do |(id1, id2), distance|
          puts "#{Career.find(id1).name} -> #{Career.find(id2).name}: #{distance}"
        end

        # Add a new adjacency to trigger updates
        create(:career_adjacency, career_type: data_science_type, adjacent: security_type)
        described_class.perform_now(data_science_type.id)

        updated = hop_distances_for_careers([software_engineer, senior_software_engineer, lead_software_engineer,
                                             senior_devops_engineer])
        puts "\nUpdated hop distances:"
        updated.each do |(id1, id2), distance|
          puts "#{Career.find(id1).name} -> #{Career.find(id2).name}: #{distance}"
        end

        expect(updated).not_to eq(initial)
        expect(updated[[software_engineer.id, senior_software_engineer.id].sort]).to eq(1) # Successor
        expect(updated[[senior_software_engineer.id, lead_software_engineer.id].sort]).to eq(1) # Successor
        expect(updated[[lead_software_engineer.id, senior_devops_engineer.id].sort]).to eq(1) # Adjacent (same level)
        expect(updated[[software_engineer.id, senior_devops_engineer.id].sort]).to eq(3) # A->B->C->E
      end
    end
  end
end
