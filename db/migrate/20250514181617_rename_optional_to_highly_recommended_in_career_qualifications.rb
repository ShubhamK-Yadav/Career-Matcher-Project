class RenameOptionalToHighlyRecommendedInCareerQualifications < ActiveRecord::Migration[7.0]
  def change
    rename_column :career_qualifications, :optional, :highly_recommended
  end
end
