require "rails_helper"

RSpec.describe Tag, type: :model do
  subject { build(:tag) }

  describe "associations" do
    it { should have_many(:item_tags).dependent(:destroy) }
    it { should have_many(:items).through(:item_tags) }
  end

  describe "validations" do
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name) }
  end

  describe "scopes" do
    let!(:tag1) { create(:tag, name: "Space Marines") }
    let!(:tag2) { create(:tag, name: "Orks") }

    describe ".ordered_by_name" do
      it "returns tags ordered by name" do
        expect(Tag.ordered_by_name.first).to eq(tag2)
      end
    end
  end
end
