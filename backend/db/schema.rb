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

ActiveRecord::Schema[8.1].define(version: 2026_07_27_101943) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pgcrypto"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "ai_chat_sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "messages", default: []
    t.string "title"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_ai_chat_sessions_on_user_id"
  end

  create_table "algorithms", force: :cascade do |t|
    t.bigint "analysis_id", null: false
    t.datetime "created_at", null: false
    t.string "mentioned_as"
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["analysis_id"], name: "index_algorithms_on_analysis_id"
  end

  create_table "analyses", force: :cascade do |t|
    t.bigint "article_id", null: false
    t.string "confidence"
    t.datetime "created_at", null: false
    t.text "dataset_description"
    t.string "dataset_type"
    t.boolean "has_dataset"
    t.text "raw_summary"
    t.string "status"
    t.datetime "updated_at", null: false
    t.index ["article_id"], name: "index_analyses_on_article_id"
  end

  create_table "app_catalogs", force: :cascade do |t|
    t.integer "app_type"
    t.datetime "created_at", null: false
    t.bigint "creator_id", null: false
    t.text "description"
    t.boolean "is_patch", default: false
    t.jsonb "json_schema"
    t.bigint "parent_version_id"
    t.bigint "root_catalog_id"
    t.integer "status"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["creator_id"], name: "index_app_catalogs_on_creator_id"
    t.index ["json_schema"], name: "index_app_catalogs_on_json_schema", using: :gin
  end

  create_table "app_versions", force: :cascade do |t|
    t.bigint "app_catalog_id", null: false
    t.string "content_hash"
    t.datetime "created_at", null: false
    t.jsonb "json_schema"
    t.datetime "updated_at", null: false
    t.integer "version_number"
    t.index ["app_catalog_id"], name: "index_app_versions_on_app_catalog_id"
    t.index ["content_hash"], name: "index_app_versions_on_content_hash"
    t.index ["json_schema"], name: "index_app_versions_on_json_schema", using: :gin
  end

  create_table "appointment_types", force: :cascade do |t|
    t.integer "category", null: false
    t.string "code", null: false
    t.string "color"
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "duration_minutes", default: 30, null: false
    t.boolean "is_active", default: true, null: false
    t.string "name", null: false
    t.text "preparation_instructions", default: [], array: true
    t.decimal "price", precision: 10, scale: 2, default: "0.0", null: false
    t.boolean "requires_preparation", default: false, null: false
    t.datetime "updated_at", null: false
    t.index ["category"], name: "index_appointment_types_on_category"
    t.index ["code"], name: "index_appointment_types_on_code", unique: true
    t.index ["is_active"], name: "index_appointment_types_on_is_active"
    t.index ["name"], name: "index_appointment_types_on_name", unique: true
  end

  create_table "appointments", force: :cascade do |t|
    t.datetime "appointment_datetime", null: false
    t.bigint "appointment_type_id", null: false
    t.text "cancellation_reason"
    t.datetime "cancelled_at"
    t.string "cancelled_by"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.bigint "doctor_id", null: false
    t.text "doctor_notes"
    t.bigint "pregnancy_id"
    t.integer "priority", default: 0, null: false
    t.text "reason"
    t.datetime "started_at"
    t.integer "status", default: 0, null: false
    t.text "symptoms", default: [], array: true
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["appointment_datetime"], name: "index_appointments_on_appointment_datetime"
    t.index ["appointment_type_id"], name: "index_appointments_on_appointment_type_id"
    t.index ["doctor_id", "appointment_datetime"], name: "index_appointments_on_doctor_and_datetime"
    t.index ["doctor_id"], name: "index_appointments_on_doctor_id"
    t.index ["pregnancy_id"], name: "index_appointments_on_pregnancy_id"
    t.index ["status"], name: "index_appointments_on_status"
    t.index ["user_id", "appointment_datetime"], name: "index_appointments_on_user_and_datetime"
    t.index ["user_id"], name: "index_appointments_on_user_id"
  end

  create_table "articles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "file_size"
    t.string "file_type"
    t.string "filename"
    t.datetime "updated_at", null: false
  end

  create_table "baby_features", force: :cascade do |t|
    t.text "action"
    t.bigint "baby_information_id", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "display_order"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["baby_information_id"], name: "index_baby_features_on_baby_information_id"
  end

  create_table "baby_informations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "emoji"
    t.string "growth_guide"
    t.string "size"
    t.datetime "updated_at", null: false
    t.string "weight"
  end

  create_table "bookings", force: :cascade do |t|
    t.string "appointment_type", null: false
    t.datetime "created_at", null: false
    t.bigint "doctor_id", null: false
    t.text "notes"
    t.integer "patient_id"
    t.string "patient_name"
    t.date "patient_proposed_date"
    t.string "patient_proposed_time"
    t.date "proposed_date"
    t.decimal "proposed_fee"
    t.string "proposed_rejection_reason"
    t.string "proposed_time"
    t.string "rejection_reason"
    t.date "requested_date"
    t.string "requested_time"
    t.bigint "slot_id"
    t.string "status", default: "pending"
    t.datetime "updated_at", null: false
    t.index ["doctor_id"], name: "index_bookings_on_doctor_id"
    t.index ["patient_id"], name: "index_bookings_on_patient_id"
    t.index ["slot_id"], name: "index_bookings_on_slot_id"
    t.index ["slot_id"], name: "index_bookings_on_slot_id_unique", unique: true
    t.index ["status"], name: "index_bookings_on_status"
  end

  create_table "calculators", force: :cascade do |t|
    t.text "clinical_purpose"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.string "specialties"
    t.datetime "updated_at", null: false
    t.text "use_case"
    t.index ["slug"], name: "index_calculators_on_slug", unique: true
  end

  create_table "categories", force: :cascade do |t|
    t.string "code"
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "course_enrollments", force: :cascade do |t|
    t.bigint "course_id", null: false
    t.datetime "created_at", null: false
    t.decimal "progress"
    t.integer "rating"
    t.string "status"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["course_id"], name: "index_course_enrollments_on_course_id"
    t.index ["user_id", "course_id"], name: "index_course_enrollments_on_user_id_and_course_id"
    t.index ["user_id"], name: "index_course_enrollments_on_user_id"
  end

  create_table "course_modules", force: :cascade do |t|
    t.bigint "course_id", null: false
    t.bigint "course_recommendation_id"
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "duration"
    t.boolean "has_mood_tracker", default: false
    t.integer "sort_order"
    t.string "status"
    t.string "title"
    t.string "trailer_url"
    t.datetime "updated_at", null: false
    t.index ["course_id"], name: "index_course_modules_on_course_id"
    t.index ["course_recommendation_id"], name: "index_course_modules_on_course_recommendation_id"
    t.index ["trailer_url"], name: "index_course_modules_on_trailer_url"
  end

  create_table "course_recommendations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "measurement_rule_id", null: false
    t.text "notes"
    t.string "pregnancy_status"
    t.string "profile_status"
    t.text "profile_why"
    t.text "reason"
    t.bigint "tracking_template_id", null: false
    t.datetime "updated_at", null: false
    t.index ["measurement_rule_id"], name: "index_course_recommendations_on_measurement_rule_id"
    t.index ["tracking_template_id"], name: "index_course_recommendations_on_tracking_template_id"
  end

  create_table "courses", force: :cascade do |t|
    t.integer "access_duration_days"
    t.string "badge_emoji"
    t.string "badge_text"
    t.string "category"
    t.jsonb "content", default: {}
    t.bigint "course_recommendation_id"
    t.datetime "created_at", null: false
    t.decimal "price", precision: 10, scale: 2, default: "0.0"
    t.datetime "published_at"
    t.string "slug"
    t.string "status"
    t.jsonb "title", default: {}
    t.datetime "updated_at", null: false
    t.jsonb "video_url", default: {}
    t.index ["course_recommendation_id"], name: "index_courses_on_course_recommendation_id"
    t.index ["price"], name: "index_courses_on_price"
  end

  create_table "credit_card_payments", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "form_data", default: {}
    t.bigint "payment_id", null: false
    t.jsonb "response_params", default: {}
    t.datetime "updated_at", null: false
    t.index ["payment_id"], name: "index_credit_card_payments_on_payment_id"
  end

  create_table "datasets", force: :cascade do |t|
    t.bigint "analysis_id"
    t.float "class_imbalance_ratio"
    t.datetime "created_at", null: false
    t.jsonb "raw_metadata", default: {}
    t.string "source_type", null: false
    t.string "status", default: "pending", null: false
    t.bigint "synthetic_dataset_session_id"
    t.string "target_column"
    t.integer "total_columns"
    t.integer "total_rows"
    t.datetime "updated_at", null: false
    t.index ["analysis_id"], name: "index_datasets_on_analysis_id"
    t.index ["synthetic_dataset_session_id"], name: "index_datasets_on_synthetic_dataset_session_id"
  end

  create_table "doctor_availability_templates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "day_of_week", null: false
    t.bigint "doctor_id", null: false
    t.time "end_time", null: false
    t.boolean "is_available", default: true
    t.time "start_time", null: false
    t.datetime "updated_at", null: false
    t.index ["doctor_id", "day_of_week"], name: "idx_avail_templates_on_doctor_and_day", unique: true
    t.index ["doctor_id"], name: "index_doctor_availability_templates_on_doctor_id"
  end

  create_table "doctor_exceptions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "doctor_id", null: false
    t.date "exception_date", null: false
    t.boolean "is_available", default: false
    t.string "reason"
    t.datetime "updated_at", null: false
    t.index ["doctor_id", "exception_date"], name: "idx_doc_exceptions_on_doctor_and_date", unique: true
    t.index ["doctor_id"], name: "index_doctor_exceptions_on_doctor_id"
  end

  create_table "doctor_unavailabilities", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "doctor_id", null: false
    t.datetime "end_datetime", null: false
    t.text "reason_description"
    t.integer "reason_type", null: false
    t.datetime "start_datetime", null: false
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["doctor_id", "start_datetime", "end_datetime"], name: "index_doctor_unavailabilities_on_doctor_and_datetime"
    t.index ["doctor_id"], name: "index_doctor_unavailabilities_on_doctor_id"
    t.index ["status"], name: "index_doctor_unavailabilities_on_status"
    t.check_constraint "end_datetime > start_datetime", name: "end_datetime_after_start"
  end

  create_table "doctors", force: :cascade do |t|
    t.text "bio"
    t.text "clinic_address"
    t.decimal "consultation_fee", precision: 10, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.text "education"
    t.string "email"
    t.decimal "fee"
    t.string "license_number", null: false
    t.string "name"
    t.string "password_digest"
    t.string "phone"
    t.decimal "rating", precision: 3, scale: 2
    t.string "specialization_title", null: false
    t.string "specialty"
    t.integer "status", default: 0, null: false
    t.integer "total_ratings", default: 0, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.time "working_hours_end", default: "2000-01-01 18:00:00"
    t.time "working_hours_start", default: "2000-01-01 09:00:00"
    t.integer "years_of_experience", default: 0, null: false
    t.index ["email"], name: "index_doctors_on_email", unique: true
    t.index ["license_number"], name: "index_doctors_on_license_number", unique: true
    t.index ["status"], name: "index_doctors_on_status"
    t.index ["user_id"], name: "index_doctors_on_user_id", unique: true
  end

  create_table "exam_answers", force: :cascade do |t|
    t.jsonb "answer_data", default: {}
    t.datetime "answered_at"
    t.datetime "created_at", null: false
    t.bigint "exam_attempt_id", null: false
    t.boolean "is_correct", default: false
    t.decimal "points_earned", precision: 10, scale: 2, default: "0.0"
    t.bigint "question_id", null: false
    t.datetime "updated_at", null: false
    t.index ["answered_at"], name: "index_exam_answers_on_answered_at"
    t.index ["exam_attempt_id", "question_id"], name: "index_exam_answers_on_exam_attempt_id_and_question_id", unique: true
    t.index ["exam_attempt_id"], name: "index_exam_answers_on_exam_attempt_id"
    t.index ["is_correct"], name: "index_exam_answers_on_is_correct"
    t.index ["question_id"], name: "index_exam_answers_on_question_id"
  end

  create_table "exam_attempts", force: :cascade do |t|
    t.integer "attempt_number", default: 1, null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.bigint "exam_id", null: false
    t.boolean "passed", default: false
    t.decimal "score", precision: 10, scale: 2, default: "0.0"
    t.decimal "score_percentage", precision: 5, scale: 2, default: "0.0"
    t.datetime "started_at", null: false
    t.integer "status", default: 0, null: false
    t.integer "time_spent_seconds", default: 0
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["completed_at"], name: "index_exam_attempts_on_completed_at"
    t.index ["exam_id", "user_id", "attempt_number"], name: "index_exam_attempts_uniqueness", unique: true
    t.index ["exam_id"], name: "index_exam_attempts_on_exam_id"
    t.index ["started_at"], name: "index_exam_attempts_on_started_at"
    t.index ["status"], name: "index_exam_attempts_on_status"
    t.index ["user_id"], name: "index_exam_attempts_on_user_id"
  end

  create_table "exam_questions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "exam_id", null: false
    t.decimal "points_override", precision: 10, scale: 2
    t.integer "position", default: 0, null: false
    t.bigint "question_id", null: false
    t.datetime "updated_at", null: false
    t.index ["exam_id", "position"], name: "index_exam_questions_on_exam_id_and_position"
    t.index ["exam_id", "question_id"], name: "index_exam_questions_on_exam_id_and_question_id", unique: true
    t.index ["exam_id"], name: "index_exam_questions_on_exam_id"
    t.index ["question_id"], name: "index_exam_questions_on_question_id"
  end

  create_table "exams", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "created_by_id", null: false
    t.text "description"
    t.integer "duration_minutes", default: 60, null: false
    t.datetime "end_time"
    t.text "instructions"
    t.integer "max_attempts", default: 1
    t.decimal "passing_score", precision: 5, scale: 2, default: "70.0"
    t.boolean "show_results_immediately", default: true
    t.boolean "shuffle_options", default: false
    t.boolean "shuffle_questions", default: false
    t.datetime "start_time"
    t.integer "status", default: 0, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["created_by_id"], name: "index_exams_on_created_by_id"
    t.index ["end_time"], name: "index_exams_on_end_time"
    t.index ["start_time"], name: "index_exams_on_start_time"
    t.index ["status"], name: "index_exams_on_status"
  end

  create_table "flipper_features", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "key", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_flipper_features_on_key", unique: true
  end

  create_table "flipper_gates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "feature_key", null: false
    t.string "key", null: false
    t.datetime "updated_at", null: false
    t.text "value"
    t.index ["feature_key", "key", "value"], name: "index_flipper_gates_on_feature_key_and_key_and_value", unique: true
  end

  create_table "invoice_attempts", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "attempt_type", null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.string "error_code"
    t.string "idempotency_key"
    t.uuid "invoice_id", null: false
    t.string "provider_code"
    t.string "request_fingerprint"
    t.string "safe_error_message"
    t.jsonb "safe_response_metadata", default: {}, null: false
    t.integer "sequence_number", null: false
    t.datetime "started_at"
    t.string "status", default: "created", null: false
    t.datetime "timed_out_at"
    t.datetime "updated_at", null: false
    t.index ["invoice_id", "sequence_number"], name: "idx_invoice_attempts_seq_uniq", unique: true
    t.index ["invoice_id"], name: "idx_invoice_attempts_one_outstanding_issuance", unique: true, where: "(((attempt_type)::text = ANY (ARRAY[('create'::character varying)::text, ('retry'::character varying)::text])) AND ((status)::text = ANY (ARRAY[('created'::character varying)::text, ('processing'::character varying)::text])))"
    t.index ["invoice_id"], name: "index_invoice_attempts_on_invoice_id"
  end

  create_table "invoice_dispatch_outbox_entries", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "enqueue_attempt_count", default: 0, null: false
    t.datetime "enqueued_at"
    t.uuid "invoice_attempt_id", null: false
    t.string "job_id"
    t.datetime "last_enqueue_attempted_at"
    t.string "last_error_code"
    t.integer "lock_version", default: 0, null: false
    t.string "safe_error_message"
    t.jsonb "safe_metadata", default: {}, null: false
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["invoice_attempt_id"], name: "idx_invoice_dispatch_outbox_attempt_uniq", unique: true
    t.index ["status", "created_at"], name: "idx_invoice_dispatch_outbox_recovery"
  end

  create_table "invoice_events", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "event_type", null: false
    t.uuid "invoice_attempt_id"
    t.uuid "invoice_id", null: false
    t.datetime "occurred_at", null: false
    t.string "safe_message"
    t.jsonb "safe_metadata", default: {}, null: false
    t.string "status_after"
    t.string "status_before"
    t.datetime "updated_at", null: false
    t.index ["invoice_attempt_id"], name: "index_invoice_events_on_invoice_attempt_id"
    t.index ["invoice_id", "occurred_at"], name: "idx_invoice_events_invoice_occurred"
  end

  create_table "invoices", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "created_at_provider_at"
    t.text "customer_address"
    t.string "customer_city"
    t.string "customer_district"
    t.string "customer_email"
    t.string "customer_name"
    t.string "customer_tax_number"
    t.string "customer_tax_office"
    t.datetime "delivery_attempted_at"
    t.string "delivery_status", default: "not_requested", null: false
    t.string "e_document_type"
    t.string "external_reference"
    t.datetime "failed_at"
    t.string "invoice_number"
    t.string "invoice_purpose", default: "sale", null: false
    t.string "last_error_code"
    t.string "last_error_message"
    t.integer "lock_version", default: 0, null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "officialized_at"
    t.string "parasut_contact_id"
    t.bigint "payment_id", null: false
    t.string "pdf_url"
    t.string "provider_code"
    t.string "provider_invoice_id"
    t.string "provider_invoice_number"
    t.string "provider_status"
    t.datetime "rejected_at"
    t.datetime "requested_at"
    t.datetime "sent_at"
    t.string "status", default: "created", null: false
    t.datetime "timed_out_at"
    t.datetime "updated_at", null: false
    t.index ["payment_id", "invoice_purpose"], name: "idx_invoices_payment_purpose_uniq", unique: true
    t.index ["payment_id"], name: "index_invoices_on_payment_id"
    t.index ["provider_code", "provider_invoice_id"], name: "idx_invoices_provider_invoice_id_uniq", unique: true, where: "(provider_invoice_id IS NOT NULL)"
  end

  create_table "jwt_blacklists", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "exp"
    t.string "jti"
    t.datetime "updated_at", null: false
    t.index ["jti"], name: "index_jwt_blacklists_on_jti"
  end

  create_table "measurement_rules", force: :cascade do |t|
    t.text "action"
    t.jsonb "compound_conditions", default: []
    t.integer "condition_type", default: 0
    t.datetime "created_at", null: false
    t.string "description"
    t.string "exact_value"
    t.decimal "max_value"
    t.decimal "min_value"
    t.integer "priority"
    t.integer "profile_status", default: 0
    t.string "required_profile_why"
    t.jsonb "scheduling_config", default: {}, null: false
    t.integer "score", default: 0
    t.string "set_why"
    t.string "severity"
    t.integer "status"
    t.datetime "updated_at", null: false
    t.bigint "variable_id", null: false
    t.string "why"
    t.index ["scheduling_config"], name: "index_measurement_rules_on_scheduling_config", using: :gin
    t.index ["variable_id"], name: "index_measurement_rules_on_variable_id"
  end

  create_table "measurements", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "data"
    t.datetime "date"
    t.bigint "measurement_rule_id"
    t.bigint "tracking_variable_id", null: false
    t.datetime "updated_at", null: false
    t.index ["measurement_rule_id"], name: "index_measurements_on_measurement_rule_id"
    t.index ["tracking_variable_id"], name: "index_measurements_on_tracking_variable_id"
  end

  create_table "mood_trackings", force: :cascade do |t|
    t.bigint "course_module_id", null: false
    t.datetime "created_at", null: false
    t.string "mood", null: false
    t.datetime "tracked_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["course_module_id"], name: "index_mood_trackings_on_course_module_id"
    t.index ["mood"], name: "index_mood_trackings_on_mood"
    t.index ["tracked_at"], name: "index_mood_trackings_on_tracked_at"
    t.index ["user_id", "course_module_id"], name: "index_mood_trackings_on_user_and_module", unique: true
    t.index ["user_id"], name: "index_mood_trackings_on_user_id"
  end

  create_table "mother_informations", force: :cascade do |t|
    t.jsonb "consult_videos"
    t.datetime "created_at", null: false
    t.text "primary_symptom"
    t.jsonb "symptom_videos"
    t.text "symptoms", default: [], array: true
    t.datetime "updated_at", null: false
    t.text "when_to_consult", default: [], array: true
  end

  create_table "package_courses", force: :cascade do |t|
    t.bigint "course_id", null: false
    t.datetime "created_at", null: false
    t.bigint "package_id", null: false
    t.datetime "updated_at", null: false
    t.index ["course_id"], name: "index_package_courses_on_course_id"
    t.index ["package_id"], name: "index_package_courses_on_package_id"
  end

  create_table "packages", force: :cascade do |t|
    t.string "badge_emoji"
    t.string "badge_text"
    t.datetime "created_at", null: false
    t.string "currency", default: "TRY"
    t.text "description"
    t.integer "duration"
    t.jsonb "features", default: []
    t.boolean "is_active", default: true
    t.boolean "is_featured", default: false
    t.integer "max_week"
    t.integer "min_week"
    t.string "name"
    t.decimal "price", precision: 10, scale: 2
    t.string "title"
    t.datetime "updated_at", null: false
  end

  create_table "patient_assignments", force: :cascade do |t|
    t.string "access_token"
    t.bigint "app_version_id", null: false
    t.bigint "clinician_id", null: false
    t.datetime "created_at", null: false
    t.datetime "due_date"
    t.bigint "patient_id", null: false
    t.integer "status", default: 0
    t.datetime "updated_at", null: false
    t.index ["access_token"], name: "index_patient_assignments_on_access_token", unique: true
    t.index ["app_version_id"], name: "index_patient_assignments_on_app_version_id"
    t.index ["clinician_id"], name: "index_patient_assignments_on_clinician_id"
    t.index ["patient_id"], name: "index_patient_assignments_on_patient_id"
  end

  create_table "patient_responses", force: :cascade do |t|
    t.float "calculated_score"
    t.datetime "created_at", null: false
    t.bigint "patient_assignment_id", null: false
    t.text "response_data_ciphertext"
    t.datetime "updated_at", null: false
    t.index ["patient_assignment_id"], name: "index_patient_responses_on_patient_assignment_id"
  end

  create_table "payments", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "payment_method", default: 0
    t.integer "status", default: 3
    t.datetime "updated_at", null: false
    t.bigint "user_payment_id", null: false
    t.index ["user_payment_id"], name: "index_payments_on_user_payment_id"
  end

  create_table "pregnancies", force: :cascade do |t|
    t.jsonb "completed_variable_ranges", default: {}, null: false
    t.datetime "created_at", null: false
    t.integer "current_week"
    t.date "estimated_delivery_date"
    t.boolean "is_active"
    t.date "last_menstrual_period"
    t.text "notes"
    t.integer "status"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["is_active"], name: "index_pregnancies_on_is_active"
    t.index ["user_id"], name: "index_pregnancies_on_user_id"
  end

  create_table "profiles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "last_risk_calculation"
    t.integer "risk_level"
    t.integer "status"
    t.integer "total_risk_score"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.string "why"
    t.index ["user_id"], name: "index_profiles_on_user_id"
  end

  create_table "questions", force: :cascade do |t|
    t.string "correct_answer", null: false
    t.datetime "created_at", null: false
    t.bigint "created_by_id", null: false
    t.integer "difficulty", default: 1, null: false
    t.text "explanation"
    t.jsonb "metadata", default: {}
    t.jsonb "options", default: {}
    t.decimal "points", precision: 10, scale: 2, default: "1.0"
    t.text "question_text", null: false
    t.integer "question_type", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.string "tags", default: [], array: true
    t.string "topic"
    t.datetime "updated_at", null: false
    t.index ["created_by_id"], name: "index_questions_on_created_by_id"
    t.index ["difficulty"], name: "index_questions_on_difficulty"
    t.index ["question_type"], name: "index_questions_on_question_type"
    t.index ["status"], name: "index_questions_on_status"
    t.index ["tags"], name: "index_questions_on_tags", using: :gin
    t.index ["topic"], name: "index_questions_on_topic"
  end

  create_table "refresh_tokens", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "expires_at", null: false
    t.boolean "revoked", default: false, null: false
    t.string "token", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["token"], name: "index_refresh_tokens_on_token", unique: true
    t.index ["user_id", "revoked"], name: "index_refresh_tokens_on_user_id_and_revoked"
    t.index ["user_id"], name: "index_refresh_tokens_on_user_id"
  end

  create_table "roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.bigint "resource_id"
    t.string "resource_type"
    t.datetime "updated_at", null: false
    t.index ["name", "resource_type", "resource_id"], name: "index_roles_on_name_and_resource_type_and_resource_id"
    t.index ["resource_type", "resource_id"], name: "index_roles_on_resource"
  end

  create_table "site_features", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "code", null: false
    t.string "color"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "expired_ui_behavior", default: "lock_completely", null: false
    t.string "icon"
    t.string "name", null: false
    t.string "no_package_click_action", default: "go_to_store", null: false
    t.string "no_package_ui_behavior", default: "lock_icon", null: false
    t.string "tr_name"
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_site_features_on_code", unique: true
  end

  create_table "slots", force: :cascade do |t|
    t.boolean "available"
    t.datetime "created_at", null: false
    t.date "date"
    t.bigint "doctor_id", null: false
    t.time "end_time"
    t.time "start_time"
    t.datetime "updated_at", null: false
    t.index ["doctor_id"], name: "index_slots_on_doctor_id"
  end

  create_table "synthetic_dataset_messages", force: :cascade do |t|
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.string "role", null: false
    t.bigint "synthetic_dataset_session_id", null: false
    t.datetime "updated_at", null: false
    t.index ["synthetic_dataset_session_id"], name: "idx_on_synthetic_dataset_session_id_20da9aad24"
  end

  create_table "synthetic_dataset_sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "generated_dataset_schema", default: {}
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
  end

  create_table "tracking_templates", force: :cascade do |t|
    t.bigint "baby_information_id"
    t.datetime "created_at", null: false
    t.bigint "mother_information_id"
    t.datetime "updated_at", null: false
    t.integer "week"
    t.index ["baby_information_id"], name: "index_tracking_templates_on_baby_information_id"
    t.index ["mother_information_id"], name: "index_tracking_templates_on_mother_information_id"
  end

  create_table "tracking_variable_schedule_logs", force: :cascade do |t|
    t.string "action", null: false
    t.datetime "applied_at", null: false
    t.datetime "created_at", null: false
    t.bigint "measurement_rule_id", null: false
    t.jsonb "metadata", default: {}, null: false
    t.bigint "tracking_variable_id"
    t.datetime "updated_at", null: false
    t.integer "week", null: false
    t.index ["measurement_rule_id", "applied_at"], name: "idx_on_measurement_rule_id_applied_at_fe7abd6a6d"
    t.index ["measurement_rule_id"], name: "index_tracking_variable_schedule_logs_on_measurement_rule_id"
    t.index ["tracking_variable_id"], name: "index_tracking_variable_schedule_logs_on_tracking_variable_id"
    t.index ["week", "action"], name: "index_tracking_variable_schedule_logs_on_week_and_action"
  end

  create_table "tracking_variable_sources", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "measurement_id"
    t.bigint "measurement_rule_id"
    t.string "pattern"
    t.string "schedule_id"
    t.bigint "source_tracking_id"
    t.decimal "source_value", precision: 10, scale: 2
    t.string "source_variable_code"
    t.integer "source_week"
    t.bigint "tracking_variable_id", null: false
    t.text "trigger_reason"
    t.datetime "updated_at", null: false
    t.index ["measurement_id"], name: "index_tracking_variable_sources_on_measurement_id"
    t.index ["measurement_id"], name: "index_tv_sources_on_measurement"
    t.index ["measurement_rule_id"], name: "index_tracking_variable_sources_on_measurement_rule_id"
    t.index ["measurement_rule_id"], name: "index_tv_sources_on_rule"
    t.index ["source_tracking_id"], name: "index_tracking_variable_sources_on_source_tracking_id"
    t.index ["source_tracking_id"], name: "index_tv_sources_on_source_tracking"
    t.index ["tracking_variable_id"], name: "index_tracking_variable_sources_on_tracking_variable_id"
    t.index ["tracking_variable_id"], name: "index_tv_sources_on_tracking_variable", unique: true
  end

  create_table "tracking_variable_templates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "days"
    t.text "help_text"
    t.integer "max"
    t.boolean "required"
    t.integer "status"
    t.string "time"
    t.bigint "tracking_template_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "variable_id", null: false
    t.string "why"
    t.index ["tracking_template_id"], name: "index_tracking_variable_templates_on_tracking_template_id"
    t.index ["variable_id"], name: "index_tracking_variable_templates_on_variable_id"
  end

  create_table "tracking_variables", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "days"
    t.text "help_text"
    t.integer "max"
    t.jsonb "pending_increments", default: {}, null: false
    t.boolean "required"
    t.integer "status"
    t.string "time"
    t.bigint "tracking_id", null: false
    t.bigint "tracking_variable_template_id"
    t.datetime "updated_at", null: false
    t.bigint "variable_id", null: false
    t.string "why"
    t.index ["required"], name: "index_tracking_variables_on_required"
    t.index ["status"], name: "index_tracking_variables_on_status"
    t.index ["tracking_id"], name: "index_tracking_variables_on_tracking_id"
    t.index ["tracking_variable_template_id"], name: "index_tracking_variables_on_tracking_variable_template_id"
    t.index ["variable_id"], name: "index_tracking_variables_on_variable_id"
  end

  create_table "trackings", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "pregnancy_id", null: false
    t.bigint "tracking_template_id", null: false
    t.datetime "updated_at", null: false
    t.integer "week"
    t.index ["pregnancy_id", "week"], name: "index_trackings_on_pregnancy_id_and_week"
    t.index ["pregnancy_id"], name: "index_trackings_on_pregnancy_id"
    t.index ["tracking_template_id"], name: "index_trackings_on_tracking_template_id"
    t.index ["week"], name: "index_trackings_on_week"
  end

  create_table "ultrasound_images", force: :cascade do |t|
    t.bigint "baby_information_id", null: false
    t.text "comment"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "week", null: false
    t.index ["baby_information_id", "week"], name: "index_ultrasound_images_on_baby_info_and_week", unique: true
    t.index ["baby_information_id"], name: "index_ultrasound_images_on_baby_information_id"
  end

  create_table "user_payments", force: :cascade do |t|
    t.decimal "amount", precision: 10, scale: 2, default: "0.0"
    t.datetime "created_at", null: false
    t.string "description"
    t.integer "status", default: 0
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_user_payments_on_user_id"
  end

  create_table "user_subscriptions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "expires_at"
    t.datetime "starts_at"
    t.integer "status"
    t.bigint "subscribable_id", null: false
    t.string "subscribable_type", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["subscribable_type", "subscribable_id"], name: "index_user_subscriptions_on_subscribable"
    t.index ["user_id"], name: "index_user_subscriptions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "avatar_url"
    t.datetime "created_at", null: false
    t.string "email"
    t.string "encrypted_password"
    t.string "first_name"
    t.string "institution"
    t.string "jti", null: false
    t.string "last_name"
    t.string "phone"
    t.string "provider"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "uid"
    t.datetime "updated_at", null: false
    t.index ["jti"], name: "index_users_on_jti", unique: true
    t.index ["provider", "uid"], name: "index_users_on_provider_and_uid", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "users_roles", id: false, force: :cascade do |t|
    t.bigint "role_id"
    t.bigint "user_id"
    t.index ["role_id"], name: "index_users_roles_on_role_id"
    t.index ["user_id", "role_id"], name: "index_users_roles_on_user_id_and_role_id"
    t.index ["user_id"], name: "index_users_roles_on_user_id"
  end

  create_table "variables", force: :cascade do |t|
    t.bigint "category_id", null: false
    t.string "code"
    t.string "control_weeks"
    t.datetime "created_at", null: false
    t.string "default_value"
    t.text "description"
    t.text "help_text"
    t.decimal "max"
    t.integer "measurement"
    t.decimal "min"
    t.string "name"
    t.text "options"
    t.text "placeholder_text"
    t.string "unit"
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_variables_on_category_id"
  end

  create_table "versions", force: :cascade do |t|
    t.datetime "created_at"
    t.string "event", null: false
    t.bigint "item_id", null: false
    t.string "item_type", null: false
    t.text "object"
    t.string "whodunnit"
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  create_table "video_faqs", force: :cascade do |t|
    t.text "answer", null: false
    t.datetime "created_at", null: false
    t.text "question", null: false
    t.integer "sort_order", default: 0
    t.datetime "updated_at", null: false
    t.bigint "video_id", null: false
    t.index ["video_id", "sort_order"], name: "index_video_faqs_on_video_id_and_sort_order"
    t.index ["video_id"], name: "index_video_faqs_on_video_id"
  end

  create_table "video_progresses", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "is_watched"
    t.decimal "last_watched_second", precision: 10, scale: 2, default: "0.0"
    t.string "status"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.bigint "video_id", null: false
    t.index ["user_id"], name: "index_video_progresses_on_user_id"
    t.index ["video_id", "user_id"], name: "index_video_progresses_on_video_id_and_user_id"
    t.index ["video_id"], name: "index_video_progresses_on_video_id"
  end

  create_table "video_resources", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "resource_type", default: "link", null: false
    t.integer "sort_order", default: 0
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.string "url"
    t.bigint "video_id", null: false
    t.index ["video_id", "sort_order"], name: "index_video_resources_on_video_id_and_sort_order"
    t.index ["video_id"], name: "index_video_resources_on_video_id"
  end

  create_table "videos", force: :cascade do |t|
    t.string "access_type", default: "free"
    t.bigint "course_module_id", null: false
    t.bigint "course_recommendation_id"
    t.datetime "created_at", null: false
    t.string "custom_thumbnail_url"
    t.text "description"
    t.integer "duration"
    t.string "link"
    t.integer "preview_duration"
    t.integer "sort_order"
    t.string "status"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["access_type"], name: "index_videos_on_access_type"
    t.index ["course_module_id"], name: "index_videos_on_course_module_id"
    t.index ["course_recommendation_id"], name: "index_videos_on_course_recommendation_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "algorithms", "analyses"
  add_foreign_key "analyses", "articles"
  add_foreign_key "app_catalogs", "app_catalogs", column: "root_catalog_id"
  add_foreign_key "app_catalogs", "app_versions", column: "parent_version_id"
  add_foreign_key "app_versions", "app_catalogs"
  add_foreign_key "appointments", "appointment_types"
  add_foreign_key "appointments", "doctors"
  add_foreign_key "appointments", "pregnancies"
  add_foreign_key "appointments", "users"
  add_foreign_key "baby_features", "baby_informations"
  add_foreign_key "bookings", "doctors"
  add_foreign_key "bookings", "slots"
  add_foreign_key "course_enrollments", "courses"
  add_foreign_key "course_enrollments", "users"
  add_foreign_key "course_modules", "course_recommendations"
  add_foreign_key "course_modules", "courses"
  add_foreign_key "course_recommendations", "measurement_rules"
  add_foreign_key "course_recommendations", "tracking_templates"
  add_foreign_key "courses", "course_recommendations"
  add_foreign_key "credit_card_payments", "payments"
  add_foreign_key "datasets", "analyses"
  add_foreign_key "datasets", "synthetic_dataset_sessions"
  add_foreign_key "doctor_availability_templates", "doctors"
  add_foreign_key "doctor_exceptions", "doctors"
  add_foreign_key "doctor_unavailabilities", "doctors"
  add_foreign_key "doctors", "users"
  add_foreign_key "exam_answers", "exam_attempts"
  add_foreign_key "exam_answers", "questions"
  add_foreign_key "exam_attempts", "exams"
  add_foreign_key "exam_attempts", "users"
  add_foreign_key "exam_questions", "exams"
  add_foreign_key "exam_questions", "questions"
  add_foreign_key "exams", "users", column: "created_by_id"
  add_foreign_key "invoice_attempts", "invoices", on_delete: :restrict
  add_foreign_key "invoice_dispatch_outbox_entries", "invoice_attempts", on_delete: :restrict
  add_foreign_key "invoice_events", "invoice_attempts", on_delete: :nullify
  add_foreign_key "invoice_events", "invoices", on_delete: :restrict
  add_foreign_key "invoices", "payments", on_delete: :restrict
  add_foreign_key "measurement_rules", "variables"
  add_foreign_key "measurements", "measurement_rules"
  add_foreign_key "measurements", "tracking_variables"
  add_foreign_key "mood_trackings", "course_modules"
  add_foreign_key "mood_trackings", "users"
  add_foreign_key "package_courses", "courses"
  add_foreign_key "package_courses", "packages"
  add_foreign_key "patient_assignments", "app_versions"
  add_foreign_key "patient_responses", "patient_assignments"
  add_foreign_key "payments", "user_payments"
  add_foreign_key "pregnancies", "users"
  add_foreign_key "profiles", "users"
  add_foreign_key "questions", "users", column: "created_by_id"
  add_foreign_key "refresh_tokens", "users"
  add_foreign_key "slots", "doctors"
  add_foreign_key "synthetic_dataset_messages", "synthetic_dataset_sessions"
  add_foreign_key "tracking_templates", "baby_informations"
  add_foreign_key "tracking_templates", "mother_informations"
  add_foreign_key "tracking_variable_schedule_logs", "measurement_rules"
  add_foreign_key "tracking_variable_schedule_logs", "tracking_variables"
  add_foreign_key "tracking_variable_sources", "measurement_rules", on_delete: :nullify
  add_foreign_key "tracking_variable_sources", "measurements", on_delete: :nullify
  add_foreign_key "tracking_variable_sources", "tracking_variables", on_delete: :cascade
  add_foreign_key "tracking_variable_sources", "trackings", column: "source_tracking_id", on_delete: :nullify
  add_foreign_key "tracking_variable_templates", "tracking_templates"
  add_foreign_key "tracking_variable_templates", "variables"
  add_foreign_key "tracking_variables", "tracking_variable_templates"
  add_foreign_key "tracking_variables", "trackings"
  add_foreign_key "tracking_variables", "variables"
  add_foreign_key "trackings", "pregnancies"
  add_foreign_key "trackings", "tracking_templates"
  add_foreign_key "ultrasound_images", "baby_informations"
  add_foreign_key "user_payments", "users"
  add_foreign_key "user_subscriptions", "users"
  add_foreign_key "variables", "categories"
  add_foreign_key "video_faqs", "videos"
  add_foreign_key "video_progresses", "users"
  add_foreign_key "video_progresses", "videos"
  add_foreign_key "video_resources", "videos"
  add_foreign_key "videos", "course_modules"
  add_foreign_key "videos", "course_recommendations"
end
