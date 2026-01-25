require "rails_helper"

RSpec.describe KitModel, type: :model do
  subject { build(:kit_model) }

  describe "associations" do
    it { should belong_to(:kit) }
  end

  describe "validations" do
    it { should validate_presence_of(:kit_id) }
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name).scoped_to(:kit_id) }
  end
end
