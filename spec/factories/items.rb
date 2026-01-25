FactoryBot.define do
  factory :item do
    association :user
    name { "Test Model" }
    item_type { :model }
    status { :not_started }
    kit_name { nil }
    notes { nil }
    parent_id { nil }

    trait :unit do
      item_type { :unit }
      name { "Test Unit" }
    end

    trait :diorama do
      item_type { :diorama }
      name { "Test Diorama" }
    end

    trait :army do
      item_type { :army }
      name { "Test Army" }
    end

    trait :with_parent do
      association :parent, factory: :item, item_type: :unit
    end

    trait :with_children do
      after(:create) do |item|
        create_list(:item, 2, parent: item)
      end
    end
  end
end
