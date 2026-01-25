FactoryBot.define do
  factory :photo do
    association :item
    status_key { nil }

    after(:build) do |photo|
      file = Tempfile.new(["test_image", ".jpg"])
      file.write("fake image content")
      file.rewind
      photo.image.attach(
        io: file,
        filename: "test_image.jpg",
        content_type: "image/jpeg"
      )
    end

    trait :with_status do
      status_key { "assembled" }
    end
  end
end
