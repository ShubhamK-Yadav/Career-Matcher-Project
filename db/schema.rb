# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.0].define(version: 2025_05_14_181617) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "answers", force: :cascade do |t|
    t.text "content"
    t.bigint "question_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["question_id"], name: "index_answers_on_question_id"
  end

  create_table "bookmarks", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "career_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["career_id"], name: "index_bookmarks_on_career_id"
    t.index ["user_id"], name: "index_bookmarks_on_user_id"
  end

  create_table "career_adjacencies", force: :cascade do |t|
    t.bigint "career_type_id", null: false
    t.bigint "adjacent_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["adjacent_id"], name: "index_career_adjacencies_on_adjacent_id"
    t.index ["career_type_id", "adjacent_id"], name: "index_career_adjacencies_on_career_type_id_and_adjacent_id", unique: true
    t.index ["career_type_id"], name: "index_career_adjacencies_on_career_type_id"
  end

  create_table "career_histories", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "career_id", null: false
    t.datetime "changed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["career_id"], name: "index_career_histories_on_career_id"
    t.index ["user_id"], name: "index_career_histories_on_user_id"
  end

  create_table "career_hop_distances", force: :cascade do |t|
    t.bigint "career_a_id", null: false
    t.bigint "career_b_id", null: false
    t.integer "hop_distance", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["career_a_id", "career_b_id"], name: "index_career_hop_distances_on_career_a_id_and_career_b_id", unique: true
    t.index ["career_a_id"], name: "index_career_hop_distances_on_career_a_id"
    t.index ["career_b_id", "career_a_id"], name: "index_career_hop_distances_on_career_b_id_and_career_a_id", unique: true
    t.index ["career_b_id"], name: "index_career_hop_distances_on_career_b_id"
    t.index ["hop_distance"], name: "index_career_hop_distances_on_hop_distance"
  end

  create_table "career_promotions", force: :cascade do |t|
    t.bigint "career_id", null: false
    t.bigint "successor_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["career_id"], name: "index_career_promotions_on_career_id"
    t.index ["successor_id"], name: "index_career_promotions_on_successor_id"
  end

  create_table "career_qualifications", force: :cascade do |t|
    t.bigint "career_id", null: false
    t.bigint "qualification_id", null: false
    t.integer "grade_format"
    t.integer "min_grade"
    t.boolean "highly_recommended"
    t.index ["career_id", "qualification_id"], name: "index_career_qualifications_on_career_id_and_qualification_id"
    t.index ["grade_format", "min_grade"], name: "index_career_qualifications_on_grade_format_and_min_grade"
    t.index ["highly_recommended"], name: "index_career_qualifications_on_highly_recommended"
    t.index ["min_grade"], name: "index_career_qualifications_on_min_grade"
  end

  create_table "career_sfia_skills", force: :cascade do |t|
    t.bigint "career_id", null: false
    t.bigint "sfia_skill_id", null: false
    t.integer "sfia_level"
    t.index ["career_id", "sfia_skill_id"], name: "index_career_sfia_skills_on_career_id_and_sfia_skill_id", unique: true
    t.index ["career_id"], name: "index_career_sfia_skills_on_career_id"
    t.index ["sfia_level"], name: "index_career_sfia_skills_on_sfia_level"
    t.index ["sfia_skill_id"], name: "index_career_sfia_skills_on_sfia_skill_id"
  end

  create_table "career_types", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.index ["title"], name: "index_career_types_on_title", unique: true
  end

  create_table "career_types_tool_and_techniques", id: false, force: :cascade do |t|
    t.bigint "career_type_id", null: false
    t.bigint "tool_and_technique_id", null: false
    t.index ["career_type_id", "tool_and_technique_id"], name: "index_career_type_tool"
    t.index ["tool_and_technique_id", "career_type_id"], name: "index_tool_career_type"
  end

  create_table "careers", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.integer "salary_upper"
    t.integer "salary_lower"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "level"
    t.bigint "career_type_id", null: false
    t.integer "job_count"
    t.index ["career_type_id"], name: "index_careers_on_career_type_id"
    t.index ["level"], name: "index_careers_on_level"
  end

  create_table "certificates", force: :cascade do |t|
    t.string "name"
    t.text "related_areas"
    t.string "category"
    t.string "external_link"
    t.text "description"
    t.text "guide"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "delayed_jobs", force: :cascade do |t|
    t.integer "priority", default: 0, null: false
    t.integer "attempts", default: 0, null: false
    t.text "handler", null: false
    t.text "last_error"
    t.datetime "run_at"
    t.datetime "locked_at"
    t.datetime "failed_at"
    t.string "locked_by"
    t.string "queue"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["priority", "run_at"], name: "delayed_jobs_priority"
  end

  create_table "features", force: :cascade do |t|
    t.string "name"
    t.string "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "shares", default: 0
    t.integer "visits", default: 0
  end

  create_table "features_plans", id: false, force: :cascade do |t|
    t.bigint "feature_id", null: false
    t.bigint "plan_id", null: false
    t.index ["feature_id", "plan_id"], name: "index_features_plans_on_feature_id_and_plan_id"
    t.index ["plan_id", "feature_id"], name: "index_features_plans_on_plan_id_and_feature_id"
  end

  create_table "geolocation_visits", force: :cascade do |t|
    t.string "country"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "industries", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_industries_on_name", unique: true
  end

  create_table "industry_careers", id: false, force: :cascade do |t|
    t.bigint "industry_id", null: false
    t.bigint "career_type_id", null: false
    t.index ["industry_id", "career_type_id"], name: "index_industry_careers_on_industry_id_and_career_type_id"
  end

  create_table "interests", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.bigint "plan_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "country"
    t.string "journey", array: true
    t.index ["plan_id"], name: "index_interests_on_plan_id"
  end

  create_table "interview_questions", force: :cascade do |t|
    t.text "content"
    t.text "answer"
    t.string "field"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "job_qualifications", force: :cascade do |t|
    t.integer "grade_format"
    t.integer "min_grade"
    t.boolean "optional"
    t.bigint "job_id", null: false
    t.bigint "qualification_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["job_id"], name: "index_job_qualifications_on_job_id"
    t.index ["qualification_id"], name: "index_job_qualifications_on_qualification_id"
  end

  create_table "job_sfia_skills", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.bigint "sfia_skill_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "sfia_level"
    t.index ["job_id", "sfia_skill_id"], name: "index_job_sfia_skills_on_job_id_and_sfia_skill_id", unique: true
    t.index ["job_id"], name: "index_job_sfia_skills_on_job_id"
    t.index ["sfia_skill_id"], name: "index_job_sfia_skills_on_sfia_skill_id"
  end

  create_table "jobs", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.bigint "industry_id", null: false
    t.bigint "career_type_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "career_id", null: false
    t.integer "views_count", default: 0, null: false
    t.index ["career_id"], name: "index_jobs_on_career_id"
    t.index ["career_type_id"], name: "index_jobs_on_career_type_id"
    t.index ["industry_id"], name: "index_jobs_on_industry_id"
  end

  create_table "mock_interviews", force: :cascade do |t|
    t.string "question"
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_mock_interviews_on_user_id"
  end

  create_table "mock_replies", force: :cascade do |t|
    t.text "content"
    t.bigint "mock_interview_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["mock_interview_id"], name: "index_mock_replies_on_mock_interview_id"
    t.index ["user_id"], name: "index_mock_replies_on_user_id"
  end

  create_table "plans", force: :cascade do |t|
    t.string "name"
    t.integer "cost_per_month"
    t.integer "max_users"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "discount"
  end

  create_table "practice_project_sfia_skills", force: :cascade do |t|
    t.bigint "practice_project_id", null: false
    t.bigint "sfia_skill_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["practice_project_id"], name: "index_practice_project_sfia_skills_on_practice_project_id"
    t.index ["sfia_skill_id"], name: "index_practice_project_sfia_skills_on_sfia_skill_id"
  end

  create_table "practice_projects", force: :cascade do |t|
    t.string "name"
    t.string "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "qualifications", force: :cascade do |t|
    t.string "title"
    t.string "prefix"
    t.text "description"
    t.integer "education_level"
    t.integer "grade_format", null: false
    t.index ["education_level"], name: "index_qualifications_on_education_level"
    t.index ["grade_format"], name: "index_qualifications_on_grade_format"
    t.index ["prefix"], name: "index_qualifications_on_prefix"
    t.index ["title"], name: "index_qualifications_on_title"
  end

  create_table "questions", force: :cascade do |t|
    t.text "content"
    t.string "email"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "archived"
    t.integer "likes"
    t.integer "dislikes"
    t.integer "stars"
  end

  create_table "reviews", force: :cascade do |t|
    t.text "content"
    t.string "name"
    t.integer "stars"
    t.integer "likes"
    t.integer "dislikes"
    t.boolean "archived"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "sessions", force: :cascade do |t|
    t.string "session_id", null: false
    t.text "data"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["session_id"], name: "index_sessions_on_session_id", unique: true
    t.index ["updated_at"], name: "index_sessions_on_updated_at"
  end

  create_table "sfia_skills", force: :cascade do |t|
    t.string "title"
    t.string "acronym"
    t.text "description"
    t.string "link"
    t.integer "time_estimation_in_weeks"
    t.index ["acronym"], name: "index_sfia_skills_on_acronym"
    t.index ["link"], name: "index_sfia_skills_on_link", unique: true
    t.index ["title"], name: "index_sfia_skills_on_title"
  end

  create_table "tool_and_techniques", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.string "url"
    t.string "category"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "user_qualifications", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "qualification_id", null: false
    t.integer "grade"
    t.index ["grade"], name: "index_user_qualifications_on_grade"
    t.index ["qualification_id"], name: "index_user_qualifications_on_qualification_id"
    t.index ["user_id", "qualification_id"], name: "index_user_qualifications_on_user_id_and_qualification_id", unique: true
    t.index ["user_id"], name: "index_user_qualifications_on_user_id"
  end

  create_table "user_sfia_skills", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "sfia_skill_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "sfia_level"
    t.index ["sfia_skill_id"], name: "index_user_sfia_skills_on_sfia_skill_id"
    t.index ["user_id", "sfia_skill_id"], name: "index_user_sfia_skills_on_user_id_and_sfia_skill_id", unique: true
    t.index ["user_id"], name: "index_user_sfia_skills_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.integer "failed_attempts", default: 0, null: false
    t.string "unlock_token"
    t.datetime "locked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "role", default: 0
    t.string "name"
    t.text "bio"
    t.string "location"
    t.bigint "career_goal_id"
    t.integer "user_type", default: 0, null: false
    t.bigint "career_id"
    t.index ["career_goal_id"], name: "index_users_on_career_goal_id"
    t.index ["career_id"], name: "index_users_on_career_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "answers", "questions"
  add_foreign_key "bookmarks", "careers"
  add_foreign_key "bookmarks", "users"
  add_foreign_key "career_adjacencies", "career_types"
  add_foreign_key "career_adjacencies", "career_types", column: "adjacent_id"
  add_foreign_key "career_histories", "careers"
  add_foreign_key "career_histories", "users"
  add_foreign_key "career_hop_distances", "careers", column: "career_a_id"
  add_foreign_key "career_hop_distances", "careers", column: "career_b_id"
  add_foreign_key "career_promotions", "careers"
  add_foreign_key "career_promotions", "careers", column: "successor_id"
  add_foreign_key "careers", "career_types"
  add_foreign_key "interests", "plans"
  add_foreign_key "job_qualifications", "jobs"
  add_foreign_key "job_qualifications", "qualifications"
  add_foreign_key "job_sfia_skills", "jobs"
  add_foreign_key "job_sfia_skills", "sfia_skills"
  add_foreign_key "jobs", "career_types"
  add_foreign_key "jobs", "careers"
  add_foreign_key "jobs", "industries"
  add_foreign_key "mock_interviews", "users"
  add_foreign_key "mock_replies", "mock_interviews"
  add_foreign_key "mock_replies", "users"
  add_foreign_key "practice_project_sfia_skills", "practice_projects"
  add_foreign_key "practice_project_sfia_skills", "sfia_skills"
  add_foreign_key "user_sfia_skills", "sfia_skills"
  add_foreign_key "user_sfia_skills", "users"
  add_foreign_key "users", "careers"
  add_foreign_key "users", "careers", column: "career_goal_id"
end
