require "rails_helper"

RSpec.describe Paint, type: :model do
  subject { build(:paint) }

  describe "associations" do
    it { should belong_to(:brand) }
    it { should have_many(:item_paints).dependent(:destroy) }
    it { should have_many(:items).through(:item_paints) }
  end

  describe "validations" do
    it { should validate_presence_of(:brand_id) }
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name).scoped_to(:brand_id) }
  end

  describe "enums" do
    it { should define_enum_for(:paint_type).with_values(base: 0, layer: 1, wash: 2, contrast: 3, ink: 4) }
  end

  describe "scopes" do
    let(:brand) { create(:paint_brand) }
    let!(:paint1) { create(:paint, brand: brand, paint_type: :base, name: "Abaddon Black") }
    let!(:paint2) { create(:paint, brand: brand, paint_type: :layer, name: "Leadbelcher") }

    describe ".by_brand" do
      it "returns paints for specific brand" do
        expect(Paint.by_brand(brand.id)).to include(paint1, paint2)
      end
    end

    describe ".by_type" do
      it "returns paints of specific type" do
        expect(Paint.by_type(:base)).to include(paint1)
        expect(Paint.by_type(:base)).not_to include(paint2)
      end
    end
  end
end
