class Dataset < ApplicationRecord
  belongs_to :analysis, optional: true
  belongs_to :synthetic_dataset_session, optional: true

  enum :source_type, {
    manual_upload: "manual_upload",
    article_extracted: "article_extracted",
    article_generated: "article_generated",
    synthetic_chat: "synthetic_chat"
  }, validate: true

  enum :status, {
    pending: "pending",
    processing: "processing",
    completed: "completed",
    failed: "failed"
  }, validate: true
end
