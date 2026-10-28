FactoryBot.define do
  factory :vendor do
    first_name { "First" }
    last_name { "Last" }
    email { "vendor@example.com" }
    password { "1a2s3d4f" }
  end
end
