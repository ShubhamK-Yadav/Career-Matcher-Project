# frozen_string_literal: true

# BookmarksController
class BookmarksController < ApplicationController
  def index
    @bookmarks = Bookmark.where(user_id: current_user.id).includes(:career)
    @bookmarks = @bookmarks.page(params[:page]).per_page(25)
  end

  def create
    career = Career.find(params[:career_id])
    bookmark = Bookmark.create(user_id: current_user.id, career_id: career.id)

    if bookmark.save
      redirect_to career, notice: 'Career bookmarked.'
    else
      redirect_to career, notice: 'Career failed to be bookmarked'
    end
  end

  def destroy
    career = Career.find(params[:career_id])
    bookmark = Bookmark.find_by(user_id: current_user.id, career_id: career.id)

    if bookmark.destroy
      redirect_back fallback_location: bookmark, notice: 'Career bookmarked destroyed.'
    else
      redirect_back fallback_location: bookmark, notice: 'Career bookmark failed to be destroyed.'
    end
  end
end
