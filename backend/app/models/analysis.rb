class Analysis < ApplicationRecord
  belongs_to :article
  has_many :algorithms, dependent: :destroy
  has_one :dataset

  enum :confidence, { low: "low", medium: "medium", high: "high" }
  enum :status, { pending: "pending", completed: "completed", failed: "failed" }
end
