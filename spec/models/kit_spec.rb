require "rails_helper"

RSpec.describe Kit, type: :model do
  subject { build(:kit) }

  describe "associations" do
    it { should have_many(:item_kits).dependent(:destroy) }
    it { should have_many(:items).through(:item_kits) }
    it { should have_many(:kit_models).dependent(:destroy) }
    it { should belong_to(:user).optional }
  end

  describe "validations" do
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name).scoped_to(:user_id).case_insensitive }
  end

  describe "callbacks" do
    it "normalizes name before validation" do
      kit = build(:kit, name: "  TEST KIT  ")
      kit.valid?
      expect(kit.name).to eq("test kit")
    end
  end

  describe "methods" do
    describe ".find_or_create_by_name" do
      it "creates a new kit if it doesn't exist" do
        expect {
          Kit.find_or_create_by_name("New Kit")
        }.to change(Kit, :count).by(1)
      end

      it "finds existing kit if it exists" do
        kit = create(:kit, name: "test kit", display_name: "Test Kit")
        found = Kit.find_or_create_by_name("Test Kit")
        expect(found).to eq(kit)
      end

      it "sets display_name when creating" do
        kit = Kit.find_or_create_by_name("Test Kit")
        expect(kit.display_name).to eq("Test Kit")
        expect(kit.name).to eq("test kit")
      end
    end
  end

  describe "scopes" do
    let!(:global_kit) { create(:kit, user_id: nil) }
    let!(:custom_kit) { create(:kit, :custom) }

    describe ".global" do
      it "returns kits without user_id" do
        expect(Kit.global).to include(global_kit)
        expect(Kit.global).not_to include(custom_kit)
      end
    end

    describe ".custom" do
      it "returns kits with user_id" do
        expect(Kit.custom).to include(custom_kit)
        expect(Kit.custom).not_to include(global_kit)
      end
    end
  end
end
