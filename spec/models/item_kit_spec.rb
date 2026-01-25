require "rails_helper"

RSpec.describe ItemKit, type: :model do
  subject { build(:item_kit) }

  describe "associations" do
    it { should belong_to(:item) }
    it { should belong_to(:kit) }
  end

  describe "validations" do
    it { should validate_presence_of(:item_id) }
    it { should validate_presence_of(:kit_id) }
    it { should validate_uniqueness_of(:kit_id).scoped_to(:item_id) }
  end
end
