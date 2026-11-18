FactoryBot.define do
  factory :payment do
    order
    provider { :visa }
    status { :paid }
    amount_cents { 10_000 }
  end
end
