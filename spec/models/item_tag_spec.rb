require "rails_helper"

RSpec.describe ItemTag, type: :model do
  subject { build(:item_tag) }

  describe "associations" do
    it { should belong_to(:item) }
    it { should belong_to(:tag) }
  end

  describe "validations" do
    it { should validate_presence_of(:item_id) }
    it { should validate_presence_of(:tag_id) }
    it { should validate_uniqueness_of(:tag_id).scoped_to(:item_id) }
  end
end
