FactoryBot.define do
  factory :user do
    email { "user#{SecureRandom.hex(4)}@example.com" }
    first_name { "John" }
    last_name { "Doe" }
    telegram_handle { nil }
    telegram_id { nil }
    timezone { "UTC" }
    locale { "en" }
    admin { false }

    trait :admin do
      admin { true }
    end

    trait :with_telegram do
      telegram_handle { "testuser" }
      telegram_id { 123456789 }
    end
  end
end
