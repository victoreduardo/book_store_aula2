class User < ApplicationRecord
  has_secure_password

  has_many :comments, dependent: :destroy
  has_many :orders,   dependent: :destroy
  has_many :sent_transfers,     class_name: "Transfer", foreign_key: :sender_id,    dependent: :destroy
  has_many :received_transfers, class_name: "Transfer", foreign_key: :recipient_id, dependent: :destroy

  validates :name,  presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :role,  inclusion: { in: %w[user admin] }

  def admin?
    role == "admin"
  end
end
