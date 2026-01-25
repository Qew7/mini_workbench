require "rails_helper"

RSpec.describe PaintBrand, type: :model do
  subject { build(:paint_brand) }

  describe "associations" do
    it { should have_many(:paints).dependent(:destroy).with_foreign_key("brand_id") }
  end

  describe "validations" do
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name) }
  end

  describe "scopes" do
    let!(:brand1) { create(:paint_brand, name: "Citadel") }
    let!(:brand2) { create(:paint_brand, name: "Vallejo") }

    describe ".ordered_by_name" do
      it "returns brands ordered by name" do
        expect(PaintBrand.ordered_by_name.first).to eq(brand1)
      end
    end
  end
end
