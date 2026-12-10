class Laboratory < ApplicationRecord
  belongs_to :department, counter_cache: :laboratories_count
  has_many :sections, dependent: :nullify
end
