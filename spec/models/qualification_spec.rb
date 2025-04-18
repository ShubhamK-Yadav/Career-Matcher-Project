# frozen_string_literal: true

# == Schema Information
#
# Table name: qualifications
#
#  id              :bigint           not null, primary key
#  description     :text
#  education_level :integer
#  grade_format    :integer          not null
#  prefix          :string
#  title           :string
#
# Indexes
#
#  index_qualifications_on_education_level  (education_level)
#  index_qualifications_on_grade_format     (grade_format)
#  index_qualifications_on_prefix           (prefix)
#  index_qualifications_on_title            (title)
#
require 'rails_helper'

RSpec.describe Qualification, type: :model do
  describe 'validations' do
    let(:qualification) { build(:qualification) }

    it 'requires title' do
      qualification.title = nil
      expect(qualification).not_to be_valid
      expect(qualification.errors[:title]).to include("can't be blank")
    end

    it 'requires prefix' do
      qualification.prefix = nil
      expect(qualification).not_to be_valid
      expect(qualification.errors[:prefix]).to include("can't be blank")
    end

    it 'requires education_level' do
      qualification.education_level = nil
      expect(qualification).not_to be_valid
      expect(qualification.errors[:education_level]).to include("can't be blank")
    end

    it 'requires grade_format' do
      qualification.grade_format = nil
      expect(qualification).not_to be_valid
      expect(qualification.errors[:grade_format]).to include("can't be blank")
    end

    it 'requires grade_format to be an integer' do
      qualification.grade_format = 'not an integer'
      expect(qualification).not_to be_valid
      expect(qualification.errors[:grade_format]).to include('is not a number')
    end
  end

  describe 'associations' do
    let(:qualification) { create(:qualification) }

    it 'has many career_qualifications' do
      expect(qualification.career_qualifications).to be_a(ActiveRecord::Associations::CollectionProxy)
    end

    it 'has many careers through career_qualifications' do
      expect(qualification.careers).to be_a(ActiveRecord::Associations::CollectionProxy)
    end

    it 'has many user_qualifications' do
      expect(qualification.user_qualifications).to be_a(ActiveRecord::Associations::CollectionProxy)
    end

    it 'has many users through user_qualifications' do
      expect(qualification.users).to be_a(ActiveRecord::Associations::CollectionProxy)
    end
  end

  describe 'dependent destroy' do
    let(:qualification) { create(:qualification) }
    let(:career) { create(:career) }
    let(:user) { create(:user) }

    it 'destroys associated career_qualifications when deleted' do
      career_qualification = create(:career_qualification, qualification: qualification, career: career)
      expect { qualification.destroy }.to change(CareerQualification, :count).by(-1)
      expect { career_qualification.reload }.to raise_error(ActiveRecord::RecordNotFound)
    end

    it 'destroys associated user_qualifications when deleted' do
      user_qualification = create(:user_qualification, qualification: qualification, user: user)
      expect { qualification.destroy }.to change(UserQualification, :count).by(-1)
      expect { user_qualification.reload }.to raise_error(ActiveRecord::RecordNotFound)
    end

    it 'does not destroy associated careers when deleted' do
      create(:career_qualification, qualification: qualification, career: career)
      expect { qualification.destroy }.not_to change(Career, :count)
      expect(career.reload).to be_present
    end

    it 'does not destroy associated users when deleted' do
      create(:user_qualification, qualification: qualification, user: user)
      expect { qualification.destroy }.not_to change(User, :count)
      expect(user.reload).to be_present
    end
  end

  describe 'GRADE_FORMATS constant' do
    it 'contains all grade formats' do
      expect(Qualification::GRADE_FORMATS.keys).to contain_exactly(0, 1, 2, 3, 4, 5)
    end

    # Just confirming it's a static constant
    it 'is frozen' do
      expect(Qualification::GRADE_FORMATS).to be_frozen
    end
  end

  describe '#grade_text' do
    context 'with percentage format (0)' do
      let(:qualification) { build(:qualification, grade_format: 0) }

      it 'returns percentage with % symbol' do
        expect(qualification.grade_text(85)).to eq('85%')
      end

      it 'handles zero and negative grades' do
        expect(qualification.grade_text(0)).to eq('0%')
        expect(qualification.grade_text(-10)).to eq('Invalid grade')
      end
    end

    context 'with GCSE 9-1 format (1)' do
      let(:qualification) { build(:qualification, grade_format: 1) }

      it 'returns correct grade for various percentages' do
        expect(qualification.grade_text(95)).to eq('9')
        expect(qualification.grade_text(70)).to eq('7')
        expect(qualification.grade_text(50)).to eq('4')
        expect(qualification.grade_text(15)).to eq('U')
      end

      it 'handles zero and negative grades' do
        expect(qualification.grade_text(0)).to eq('U')
        expect(qualification.grade_text(-10)).to eq('Invalid grade')
      end
    end

    context 'with GCSE/A-Level format (2)' do
      let(:qualification) { build(:qualification, grade_format: 2) }

      it 'returns correct grade for various percentages' do
        expect(qualification.grade_text(85)).to eq('A*')
        expect(qualification.grade_text(70)).to eq('A')
        expect(qualification.grade_text(50)).to eq('C')
        expect(qualification.grade_text(15)).to eq('U')
      end

      it 'handles zero and negative grades' do
        expect(qualification.grade_text(0)).to eq('U')
        expect(qualification.grade_text(-10)).to eq('Invalid grade')
      end
    end

    context 'with BTEC format (3)' do
      let(:qualification) { build(:qualification, grade_format: 3) }

      it 'returns correct grade for various percentages' do
        expect(qualification.grade_text(85)).to eq('D*')
        expect(qualification.grade_text(70)).to eq('D')
        expect(qualification.grade_text(50)).to eq('M')
        expect(qualification.grade_text(30)).to eq('P')
        expect(qualification.grade_text(15)).to eq('F')
      end

      it 'handles zero and negative grades' do
        expect(qualification.grade_text(0)).to eq('F')
        expect(qualification.grade_text(-10)).to eq('Invalid grade')
      end
    end

    context 'with pass/fail format (4)' do
      let(:qualification) { build(:qualification, grade_format: 4) }

      it 'returns correct grade for various percentages' do
        expect(qualification.grade_text(60)).to eq('Pass')
        expect(qualification.grade_text(40)).to eq('Fail')
      end

      it 'handles zero and negative grades' do
        expect(qualification.grade_text(0)).to eq('Fail')
        expect(qualification.grade_text(-10)).to eq('Invalid grade')
      end
    end

    context 'with degree format (5)' do
      let(:qualification) { build(:qualification, grade_format: 5) }

      it 'returns correct grade for various percentages' do
        expect(qualification.grade_text(75)).to eq('First')
        expect(qualification.grade_text(65)).to eq('2:1')
        expect(qualification.grade_text(55)).to eq('2:2')
        expect(qualification.grade_text(45)).to eq('Third')
        expect(qualification.grade_text(30)).to eq('Fail')
      end

      it 'handles zero and negative grades' do
        expect(qualification.grade_text(0)).to eq('Fail')
        expect(qualification.grade_text(-10)).to eq('Invalid grade')
      end
    end

    context 'with invalid grade format' do
      let(:qualification) { build(:qualification, grade_format: 999) }

      it 'returns unknown format message' do
        expect(qualification.grade_text(50)).to eq('Unknown format')
      end
    end

    context 'with non-integer grade' do
      let(:qualification) { build(:qualification, grade_format: 0) }

      it 'raises ArgumentError' do
        expect { qualification.grade_text('85') }.to raise_error(ArgumentError, 'Grade must be an integer')
      end
    end
  end
end
