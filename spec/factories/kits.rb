FactoryBot.define do
  factory :kit do
    name { "intercessor squad" }
    display_name { "Intercessor Squad" }
    user_id { nil }
    notes { nil }

    trait :custom do
      association :user
    end
  end
end
