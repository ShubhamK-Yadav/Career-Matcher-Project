# frozen_string_literal: true

# == Schema Information
#
# Table name: bookmarks
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  career_id  :bigint           not null
#  user_id    :bigint           not null
#
# Indexes
#
#  index_bookmarks_on_career_id  (career_id)
#  index_bookmarks_on_user_id    (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (career_id => careers.id)
#  fk_rails_...  (user_id => users.id)
#
class Bookmark < ApplicationRecord
  belongs_to :user
  belongs_to :career

  validates :user_id, uniqueness: { scope: :career_id, message: 'has already bookmarked this career' }
end
