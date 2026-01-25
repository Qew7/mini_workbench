FactoryBot.define do
  factory :paint do
    association :brand, factory: :paint_brand
    line { "Base" }
    name { "Abaddon Black" }
    hex_color { "#000000" }
    paint_type { :base }
  end
end
