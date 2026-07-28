class SyntheticDatasetMessage < ApplicationRecord
  belongs_to :synthetic_dataset_session

  enum :role, {
    user: "user",
    assistant: "assistant"
  }, validate: true
end
