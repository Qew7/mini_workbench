require "rails_helper"

RSpec.describe ItemPaint, type: :model do
  subject { build(:item_paint, item: create(:item), paint: create(:paint)) }

  describe "associations" do
    it { should belong_to(:item) }
    it { should belong_to(:paint) }
  end

  describe "validations" do
    it { should validate_presence_of(:item_id) }
    it { should validate_presence_of(:paint_id) }
    it { should validate_uniqueness_of(:paint_id).scoped_to(:item_id) }
  end
end
