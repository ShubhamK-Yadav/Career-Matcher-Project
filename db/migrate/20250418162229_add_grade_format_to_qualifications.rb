class AddGradeFormatToQualifications < ActiveRecord::Migration[7.0]
  def change
    add_column :qualifications, :grade_format, :integer, null: false
    add_index :qualifications, :grade_format
  end
end
