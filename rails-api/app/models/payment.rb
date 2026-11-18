class Payment < ApplicationRecord
  validates :provider, :status, :amount_cents, presence: true
  enum :provider, { visa: 0, master: 1, banked: 2, stripe: 3 }
  enum :status, { initiated: 0, paid: 1, rejected: 2 }

  belongs_to :order
end
