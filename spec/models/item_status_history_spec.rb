require "rails_helper"

RSpec.describe ItemStatusHistory, type: :model do
  describe "associations" do
    it { should belong_to(:item) }
    it { should belong_to(:changed_by).optional.class_name("User") }
  end

  describe "validations" do
    it { should validate_presence_of(:item_id) }
    it { should validate_presence_of(:new_status) }

    it "sets changed_at automatically on create" do
      history = build(:item_status_history, changed_at: nil)
      history.valid?
      expect(history.changed_at).to be_present
    end
  end

  describe "scopes" do
    let(:item) { create(:item) }
    let!(:history1) { create(:item_status_history, item: item, changed_at: 2.days.ago) }
    let!(:history2) { create(:item_status_history, item: item, changed_at: 1.day.ago) }

    describe ".for_item" do
      it "returns history for specific item" do
        expect(ItemStatusHistory.for_item(item.id)).to include(history1, history2)
      end
    end

    describe ".ordered_by_changed" do
      it "returns history ordered by changed_at" do
        expect(ItemStatusHistory.ordered_by_changed.first).to eq(history1)
      end
    end
  end
end
