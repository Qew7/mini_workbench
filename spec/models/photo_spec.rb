require "rails_helper"

RSpec.describe Photo, type: :model do
  describe "associations" do
    it { should belong_to(:item) }
    it { should have_one(:cover_item).class_name("Item") }
  end

  describe "validations" do
    it { should validate_presence_of(:item_id) }
  end

  describe "scopes" do
    let(:item) { create(:item) }
    let!(:photo_with_status) { create(:photo, item: item, status_key: "assembled") }
    let!(:photo_without_status) { create(:photo, item: item, status_key: nil) }

    describe ".by_status" do
      it "returns photos with specific status" do
        expect(Photo.by_status("assembled")).to include(photo_with_status)
        expect(Photo.by_status("assembled")).not_to include(photo_without_status)
      end
    end

    describe ".without_status" do
      it "returns photos without status" do
        expect(Photo.without_status).to include(photo_without_status)
        expect(Photo.without_status).not_to include(photo_with_status)
      end
    end
  end
end
