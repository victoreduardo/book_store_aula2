class Order < ApplicationRecord
  belongs_to :user
  belongs_to :book

  validates :total,  presence: true
  validates :status, inclusion: { in: %w[pending completed cancelled] }
end
