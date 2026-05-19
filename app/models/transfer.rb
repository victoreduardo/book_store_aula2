class Transfer < ApplicationRecord
  belongs_to :sender,    class_name: "User"
  belongs_to :recipient, class_name: "User"

  validates :amount, presence: true, numericality: { greater_than: 0 }

  before_create :deduct_from_sender

  private

  def deduct_from_sender
    if sender.credits < amount
      errors.add(:base, "Créditos insuficientes")
      throw(:abort)
    end
    sender.update_columns(credits: sender.credits - amount)
    recipient.update_columns(credits: recipient.credits + amount)
  end
end
