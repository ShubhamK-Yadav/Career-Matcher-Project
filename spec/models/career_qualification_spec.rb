# frozen_string_literal: true

# == Schema Information
#
# Table name: career_qualifications
#
#  id               :bigint           not null, primary key
#  min_grade        :integer
#  optional         :boolean
#  career_id        :bigint           not null
#  qualification_id :bigint           not null
#
# Indexes
#
#  index_career_qualifications_on_career_id                       (career_id)
#  index_career_qualifications_on_career_id_and_qualification_id  (career_id,qualification_id) UNIQUE
#  index_career_qualifications_on_min_grade                       (min_grade)
#  index_career_qualifications_on_optional                        (optional)
#  index_career_qualifications_on_qualification_id                (qualification_id)
#
require 'rails_helper'

RSpec.describe CareerQualification, type: :model do
  describe 'associations' do
    let(:career_qualification) { create(:career_qualification) }

    it 'belongs to a career' do
      expect(career_qualification.career).to be_a(Career)
    end

    it 'belongs to a qualification' do
      expect(career_qualification.qualification).to be_a(Qualification)
    end
  end

  describe 'validations' do
    let(:career) { create(:career) }
    let(:qualification) { create(:qualification) }

    it 'validates uniqueness of career_id scoped to qualification_id' do
      create(:career_qualification, career: career, qualification: qualification)
      duplicate = build(:career_qualification, career: career, qualification: qualification)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:career_id]).to include('already has this qualification')
    end
  end

  describe 'grade_text function' do
    context 'with GCSE 9-1 format' do
      let(:qualification) { create(:gcse, grade_format: 1) }
      let(:career_qualification) { create(:career_qualification, qualification: qualification, min_grade: 70) }

      it 'displays minimum grade in 9-1 format' do
        expect(career_qualification.grade_text).to eq('7')
      end
    end

    context 'with GCSE/A-Level format' do
      let(:qualification) { create(:a_level, grade_format: 2) }
      let(:career_qualification) { create(:career_qualification, qualification: qualification, min_grade: 70) }

      it 'displays minimum grade in letter format' do
        expect(career_qualification.grade_text).to eq('A')
      end
    end

    context 'with degree format' do
      let(:qualification) { create(:bachelors_honours_degree, grade_format: 5) }
      let(:career_qualification) { create(:career_qualification, qualification: qualification, min_grade: 60) }

      it 'displays minimum grade in degree classification format' do
        expect(career_qualification.grade_text).to eq('2:1')
      end
    end

    context 'with pass/fail format' do
      let(:qualification) { create(:cisco_certification, grade_format: 4) }
      let(:career_qualification) { create(:career_qualification, qualification: qualification, min_grade: 50) }

      it 'displays minimum grade in pass/fail format' do
        expect(career_qualification.grade_text).to eq('Pass')
      end
    end

    context 'is not valid with' do
      let(:qualification) { create(:qualification) }

      it 'null minimum grade' do
        career_qualification = build(:career_qualification, qualification: qualification, min_grade: nil)
        expect(career_qualification).not_to be_valid
        expect(career_qualification.errors[:min_grade]).to include("can't be blank")
        expect(career_qualification.errors[:min_grade]).to include('must be a valid grade')
      end

      it 'non-integer minimum grade' do
        career_qualification = build(:career_qualification, qualification: qualification, min_grade: 'A')
        expect(career_qualification).not_to be_valid
        expect(career_qualification.errors[:min_grade]).to include('must be a valid grade')
      end

      it 'minimum grade less than 0' do
        career_qualification = build(:career_qualification, qualification: qualification, min_grade: -1)
        expect(career_qualification).not_to be_valid
        expect(career_qualification.errors[:min_grade]).to include('must be a valid grade')
      end
      
      it 'minimum grade greater than 100' do
        career_qualification = build(:career_qualification, qualification: qualification, min_grade: 101)
        expect(career_qualification).not_to be_valid
        expect(career_qualification.errors[:min_grade]).to include('must be a valid grade')
      end
    end
  end
end
