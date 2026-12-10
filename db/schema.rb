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

ActiveRecord::Schema[8.1].define(version: 2026_12_10_132000) do
  create_table "activity_logs", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "action", null: false
    t.datetime "created_at", null: false
    t.string "summary", null: false
    t.bigint "target_id"
    t.string "target_type"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["created_at"], name: "index_activity_logs_on_created_at"
    t.index ["target_type", "target_id"], name: "index_activity_logs_on_target_type_and_target_id"
    t.index ["user_id"], name: "index_activity_logs_on_user_id"
  end

  create_table "classlists", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "grade"
    t.bigint "section_id", null: false
    t.bigint "student_id", null: false
    t.datetime "updated_at", null: false
    t.index ["section_id"], name: "index_classlists_on_section_id"
    t.index ["student_id"], name: "index_classlists_on_student_id"
  end

  create_table "departments", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "laboratories_count"
    t.string "location"
    t.string "name"
    t.integer "students_count"
    t.integer "teachers_count"
    t.datetime "updated_at", null: false
  end

  create_table "laboratories", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "department_id", null: false
    t.string "location"
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["department_id"], name: "index_laboratories_on_department_id"
  end

  create_table "sections", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "laboratory_id"
    t.integer "max_capacity", default: 40, null: false
    t.string "name"
    t.string "room"
    t.integer "student_count", default: 0
    t.bigint "subject_id", null: false
    t.string "timeslot"
    t.datetime "updated_at", null: false
    t.index ["laboratory_id"], name: "index_sections_on_laboratory_id"
    t.index ["subject_id"], name: "index_sections_on_subject_id"
  end

  create_table "students", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "department_id", null: false
    t.string "first_name"
    t.string "last_name"
    t.string "middle_name"
    t.string "name"
    t.integer "number_of_units", default: 0
    t.string "program"
    t.integer "subjects_count", default: 0
    t.float "tuition_fee", limit: 53, default: 0.0
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.integer "year_level"
    t.index ["department_id"], name: "index_students_on_department_id"
    t.index ["user_id"], name: "index_students_on_user_id", unique: true
  end

  create_table "subjects", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.integer "number_of_units", default: 3
    t.float "per_unit_rate", limit: 53, default: 1000.0
    t.integer "section_count", default: 0
    t.bigint "teacher_id", null: false
    t.datetime "updated_at", null: false
    t.index ["teacher_id"], name: "index_subjects_on_teacher_id"
  end

  create_table "teachers", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "department_id", null: false
    t.string "email"
    t.float "monthly_salary", default: 0.0
    t.string "name"
    t.float "per_unit_rate", default: 0.0
    t.string "specialization"
    t.datetime "updated_at", null: false
    t.index ["department_id"], name: "index_teachers_on_department_id"
  end

  create_table "users", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "role", default: "staff", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "activity_logs", "users"
  add_foreign_key "classlists", "sections"
  add_foreign_key "classlists", "students"
  add_foreign_key "laboratories", "departments"
  add_foreign_key "sections", "laboratories"
  add_foreign_key "sections", "subjects"
  add_foreign_key "students", "departments"
  add_foreign_key "students", "users"
  add_foreign_key "subjects", "teachers"
  add_foreign_key "teachers", "departments"
end
