class CreateJoinTableCareerTypesToolAndTechniques < ActiveRecord::Migration[7.0]
  def change
    create_join_table :career_types, :tool_and_techniques do |t|
      t.index [:career_type_id, :tool_and_technique_id], name: 'index_career_type_tool'
      t.index [:tool_and_technique_id, :career_type_id], name: 'index_tool_career_type'
    end
  end
end
