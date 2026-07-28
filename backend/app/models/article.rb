class Article < ApplicationRecord
  has_one :analysis, dependent: :destroy
end
