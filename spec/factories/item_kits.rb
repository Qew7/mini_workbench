FactoryBot.define do
  factory :item_kit do
    association :item
    association :kit
  end
end
