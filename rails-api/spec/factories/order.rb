FactoryBot.define do
  factory :order do
    customer
    status { :placed }
    total_cents { 2_300 }
    placed_at { Time.current }
  end
end
