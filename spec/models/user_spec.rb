require "rails_helper"

RSpec.describe User, type: :model do
  describe "associations" do
    it { should have_many(:items).dependent(:destroy) }
    it { should have_many(:kits).dependent(:destroy) }
    it { should have_many(:item_status_histories).dependent(:nullify) }
  end

  describe "validations" do
    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:email).case_insensitive }
    it { should validate_uniqueness_of(:telegram_id).allow_nil }
    it { should validate_inclusion_of(:locale).in_array(%w[en ru]).allow_nil }
  end

  describe "methods" do
    describe "#full_name" do
      it "returns first and last name when both present" do
        user = build(:user, first_name: "John", last_name: "Doe")
        expect(user.full_name).to eq("John Doe")
      end

      it "returns email prefix when name is missing" do
        user = build(:user, first_name: nil, last_name: nil, email: "test@example.com")
        expect(user.full_name).to eq("test")
      end
    end

    describe "#admin?" do
      it "returns true for admin users" do
        user = build(:user, :admin)
        expect(user.admin?).to be true
      end

      it "returns false for regular users" do
        user = build(:user)
        expect(user.admin?).to be false
      end
    end
  end

  describe "scopes" do
    let!(:admin_user) { create(:user, :admin) }
    let!(:regular_user) { create(:user) }

    describe ".admins" do
      it "returns only admin users" do
        expect(User.admins).to include(admin_user)
        expect(User.admins).not_to include(regular_user)
      end
    end

    describe ".regular_users" do
      it "returns only regular users" do
        expect(User.regular_users).to include(regular_user)
        expect(User.regular_users).not_to include(admin_user)
      end
    end
  end
end
