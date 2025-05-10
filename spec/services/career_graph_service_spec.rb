# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CareerGraphService do
  let(:career_type) { create(:career_type, title: 'Software Development') } # Career Type ID #1
  let(:career_type_2) { create(:career_type, title: 'DevOps') } # Career Type ID #2
  
  # Create a chain of careers in Software Development
  let(:junior_dev) { create(:career, career_type: career_type, name: 'Junior Developer', level: 1) } # Career ID #1
  let(:mid_dev) { create(:career, career_type: career_type, name: 'Mid Developer', level: 2) } # Career ID #2
  let(:senior_dev) { create(:career, career_type: career_type, name: 'Senior Developer', level: 3) } # Career ID #3
  
  # Create a chain of careers in DevOps
  let(:junior_devops) { create(:career, career_type: career_type_2, name: 'Junior DevOps', level: 1) } # Career ID #4
  let(:mid_devops) { create(:career, career_type: career_type_2, name: 'Mid DevOps', level: 2) }       # Career ID #5
  let(:senior_devops) { create(:career, career_type: career_type_2, name: 'Senior DevOps', level: 3) } # Career ID #6

  # Create some skills and qualifications
  let(:programming_skill) { create(:sfia_skill, title: 'Programming', acronym: 'PROG') }
  let(:devops_skill) { create(:sfia_skill, title: 'DevOps', acronym: 'DEVO') }
  let(:degree) { create(:qualification, title: 'Computer Science Degree') }

  before do
    # Set up career promotions
    create(:career_promotion, career: junior_dev, successor: mid_dev)       # Link 1-2
    create(:career_promotion, career: mid_dev, successor: senior_dev)       # Link 2-3
    create(:career_promotion, career: junior_devops, successor: mid_devops) # Link 4-5
    create(:career_promotion, career: mid_devops, successor: senior_devops) # Link 5-6

    # Set up adjacent career types
    create(:career_adjacency, career_type: career_type, adjacent: career_type_2)
    # Links 
    # 1 - 4, 2 - 5, 3 -6

    # Add skills to careers
    create(:career_sfia_skill, career: junior_dev, sfia_skill: programming_skill, sfia_level: 3)
    create(:career_sfia_skill, career: mid_dev, sfia_skill: programming_skill, sfia_level: 4)
    create(:career_sfia_skill, career: senior_dev, sfia_skill: programming_skill, sfia_level: 5)
    create(:career_sfia_skill, career: junior_devops, sfia_skill: devops_skill, sfia_level: 3)
    create(:career_sfia_skill, career: mid_devops, sfia_skill: devops_skill, sfia_level: 4)
    create(:career_sfia_skill, career: senior_devops, sfia_skill: devops_skill, sfia_level: 5)

    # Add qualifications
    create(:career_qualification, career: junior_dev, qualification: degree)
    create(:career_qualification, career: junior_devops, qualification: degree)

    # Calculate hop distances
    CareerHopDistanceService.new.recalculate_all
  end

  describe '#generate_graph' do
    context 'without a current career' do
      let(:service) { described_class.new(Career.all) }
      let(:graph) { service.generate_graph }

      it 'returns all careers as nodes' do
        expect(graph[:nodes].length).to eq(6)
        expect(graph[:nodes].map { |n| n[:name] }).to contain_exactly(
          'Junior Developer', 'Mid Developer', 'Senior Developer',
          'Junior DevOps', 'Mid DevOps', 'Senior DevOps'
        )
      end

      it 'includes all promotion and adjacency edges' do
        expect(graph[:edges].length).to eq(7) # 4 promotions + 3 adjacency pairings
      end

      it 'includes career details in nodes' do
        junior_dev_node = graph[:nodes].find { |n| n[:name] == 'Junior Developer' }
        expect(junior_dev_node).to include(
          level: 1,
          career_type: 'Software Development',
          sfia_skills: array_including(
            hash_including(
              title: 'Programming',
              level: 3
            )
          ),
          qualifications: array_including(
            hash_including(
              title: 'Computer Science Degree'
            )
          )
        )
      end
    end

    context 'with a current career' do
      let(:service) { described_class.new(Career.all) }
      let(:graph) { service.generate_graph(junior_dev.id) }

      it 'includes hop distances in nodes' do
        junior_dev_node = graph[:nodes].find { |n| n[:id] == junior_dev.id }
        expect(junior_dev_node[:hop_distance]).to be_nil

        mid_dev_node = graph[:nodes].find { |n| n[:id] == mid_dev.id }
        expect(mid_dev_node[:hop_distance]).to eq(1)

        senior_dev_node = graph[:nodes].find { |n| n[:id] == senior_dev.id }
        expect(senior_dev_node[:hop_distance]).to eq(2)

        junior_devops_node = graph[:nodes].find { |n| n[:id] == junior_devops.id }
        expect(junior_devops_node[:hop_distance]).to eq(1)
      end

      it 'includes correct edge types' do
        promotion_edges = graph[:edges].select { |e| e[:type] == 'successor' }
        adjacent_edges = graph[:edges].select { |e| e[:type] == 'adjacent' }

        expect(promotion_edges.length).to eq(4) # All promotion relationships
        expect(adjacent_edges.length).to eq(3) # Only 3 adjacency relationship
      end
    end

    context 'with a career goal' do
      let(:service) { described_class.new(Career.all) }
      let(:graph) { service.generate_graph(junior_dev.id) }

      it 'includes goal path information' do
        # The graph should include all nodes in the path from junior_dev to senior_devops
        expect(graph[:nodes].map { |n| n[:name] }).to include(
          'Junior Developer',
          'Mid Developer',
          'Senior Developer',
          'Junior DevOps',
          'Mid DevOps',
          'Senior DevOps'
        )
      end

      it 'includes correct hop distances' do
        senior_devops_node = graph[:nodes].find { |n| n[:id] == senior_devops.id }
        expect(senior_devops_node[:hop_distance]).to eq(3) # Junior Dev -> Mid Dev -> Senior Dev -> Senior DevOps
      end
    end
  end
end 