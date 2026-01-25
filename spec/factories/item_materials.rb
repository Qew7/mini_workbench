FactoryBot.define do
  factory :item_material do
    association :item
    association :material
  end
end
