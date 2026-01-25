require "rails_helper"

RSpec.describe ItemMaterial, type: :model do
  subject { build(:item_material) }

  describe "associations" do
    it { should belong_to(:item) }
    it { should belong_to(:material) }
  end

  describe "validations" do
    it { should validate_presence_of(:item_id) }
    it { should validate_presence_of(:material_id) }
    it { should validate_uniqueness_of(:material_id).scoped_to(:item_id) }
  end
end
