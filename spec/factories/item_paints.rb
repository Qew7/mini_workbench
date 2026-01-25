FactoryBot.define do
  factory :item_paint do
    association :item
    association :paint
    usage_note { nil }
  end
end
