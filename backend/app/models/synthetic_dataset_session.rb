class SyntheticDatasetSession < ApplicationRecord
  has_many :synthetic_dataset_messages, dependent: :destroy
  has_one :dataset

  enum :status, {
    active: "active",
    completed: "completed"
  }, validate: true
end
