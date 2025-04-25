# frozen_string_literal: true

# == Schema Information
#
# Table name: jobs
#
#  id             :bigint           not null, primary key
#  description    :text
#  title          :string
#  views_count    :integer          default(0), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  career_id      :bigint           not null
#  career_type_id :bigint           not null
#  industry_id    :bigint           not null
#
# Indexes
#
#  index_jobs_on_career_id       (career_id)
#  index_jobs_on_career_type_id  (career_type_id)
#  index_jobs_on_industry_id     (industry_id)
#
# Foreign Keys
#
#  fk_rails_...  (career_id => careers.id)
#  fk_rails_...  (career_type_id => career_types.id)
#  fk_rails_...  (industry_id => industries.id)
#
FactoryBot.define do
  factory :job do
    title { 'MyString' }
    description { 'MyText' }
    industry { nil }
    career_type { nil }
  end
end
