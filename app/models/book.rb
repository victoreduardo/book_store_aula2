class Book < ApplicationRecord
  has_many :comments, dependent: :destroy
  has_many :orders,   dependent: :destroy

  validates :title,  presence: true
  validates :author, presence: true
end
