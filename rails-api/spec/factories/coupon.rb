FactoryBot.define do
  factory :coupon do
    sequence(:code) { |n| "CODE#{n}" }
    discount_type { :percent }
    value { 10.0 }
    valid_from { 1.day.from_now }
    valid_until { 10.days.from_now }
    usage_limit { 100 }
  end
end
