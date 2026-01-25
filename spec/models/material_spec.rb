require "rails_helper"

RSpec.describe Material, type: :model do
  subject { build(:material) }

  describe "associations" do
    it { should have_many(:item_materials).dependent(:destroy) }
    it { should have_many(:items).through(:item_materials) }
  end

  describe "validations" do
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name) }
  end

  describe "scopes" do
    let!(:material1) { create(:material, name: "Plastic") }
    let!(:material2) { create(:material, name: "Resin") }

    describe ".ordered_by_name" do
      it "returns materials ordered by name" do
        expect(Material.ordered_by_name.first).to eq(material1)
      end
    end
  end
end
