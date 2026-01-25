FactoryBot.define do
  factory :item_status_history do
    association :item
    old_status { nil }
    new_status { 0 }
    changed_at { Time.current }
    changed_by_id { nil }

    trait :with_user do
      association :changed_by, factory: :user
    end
  end
end
