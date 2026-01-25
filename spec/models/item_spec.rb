require "rails_helper"

RSpec.describe Item, type: :model do
  describe "associations" do
    it { should belong_to(:user) }
    it { should belong_to(:parent).optional.class_name("Item") }
    it { should have_many(:children).class_name("Item") }
    it { should belong_to(:cover_photo).optional.class_name("Photo") }
    it { should have_many(:photos).dependent(:destroy) }
    it { should have_many(:item_kits).dependent(:destroy) }
    it { should have_many(:kits).through(:item_kits) }
    it { should have_many(:item_materials).dependent(:destroy) }
    it { should have_many(:materials).through(:item_materials) }
    it { should have_many(:item_paints).dependent(:destroy) }
    it { should have_many(:paints).through(:item_paints) }
    it { should have_many(:item_tags).dependent(:destroy) }
    it { should have_many(:tags).through(:item_tags) }
    it { should have_many(:item_status_histories).dependent(:destroy) }
  end

  describe "enums" do
    it "defines item_type enum with correct values" do
      expect(Item.item_types).to eq({ "model" => 0, "unit" => 1, "diorama" => 2, "army" => 3 })
    end

    it { should define_enum_for(:status).with_values(dropped: -200, on_hold: -100, not_started: 0, planned: 25, scheduled: 50, assembled: 100, primed: 200, base_coated: 300, shaded: 350, highlighted: 400, detailing: 450, weathering: 470, finishing: 480, completed: 500) }

    describe "item_type enum methods" do
      it "defines prefixed methods" do
        item = build(:item, item_type: :model)
        expect(item.item_type_model?).to be true
        expect(item.item_type_unit?).to be false

        item.item_type = :unit
        expect(item.item_type_unit?).to be true
        expect(item.item_type_model?).to be false
      end

      it "defines prefixed scopes" do
        create(:item, item_type: :model)
        create(:item, item_type: :unit)

        expect(Item.item_type_model.count).to eq(1)
        expect(Item.item_type_unit.count).to eq(1)
      end
    end
  end

  describe "validations" do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:item_type) }
    it { should validate_presence_of(:status) }

    describe "#valid_parent_type" do
      it "allows model to be child of unit" do
        parent = create(:item, item_type: :unit)
        child = build(:item, item_type: :model, parent: parent)
        expect(child).to be_valid
      end

      it "allows unit to be child of army" do
        parent = create(:item, item_type: :army)
        child = build(:item, item_type: :unit, parent: parent)
        expect(child).to be_valid
      end

      it "allows model to be child of diorama" do
        parent = create(:item, item_type: :diorama)
        child = build(:item, item_type: :model, parent: parent)
        expect(child).to be_valid
      end

      it "does not allow model to be child of model" do
        parent = create(:item, item_type: :model)
        child = build(:item, item_type: :model, parent: parent)
        expect(child).not_to be_valid
        expect(child.errors[:parent_id]).to include("model cannot have model as parent")
      end

      it "does not allow unit to be child of unit" do
        parent = create(:item, item_type: :unit)
        child = build(:item, item_type: :unit, parent: parent)
        expect(child).not_to be_valid
        expect(child.errors[:parent_id]).to include("unit cannot have unit as parent")
      end

      it "does not allow army to be child of unit" do
        parent = create(:item, item_type: :unit)
        child = build(:item, item_type: :army, parent: parent)
        expect(child).not_to be_valid
        expect(child.errors[:parent_id]).to include("army cannot have unit as parent")
      end
    end

    describe "#no_circular_reference" do
      it "prevents direct self-reference for model (blocked by valid_parent_type)" do
        item = create(:item, item_type: :model)
        item.parent_id = item.id
        expect(item).not_to be_valid
        expect(item.errors[:parent_id]).to include("model cannot have model as parent")
      end

      it "prevents circular reference through parent chain" do
        parent = create(:item, item_type: :army)
        child = create(:item, item_type: :unit, parent: parent)
        grandchild = create(:item, item_type: :model, parent: child)

        parent.parent_id = grandchild.id
        expect(parent).not_to be_valid
        expect(parent.errors[:parent_id]).to include("cannot create circular reference")
      end

      it "allows valid parent-child relationship" do
        parent = create(:item, item_type: :army)
        child = build(:item, item_type: :unit, parent: parent)
        expect(child).to be_valid
      end
    end

    describe "#max_hierarchy_depth" do
      before do
        allow(Rails.application.config).to receive(:max_item_hierarchy_depth).and_return(3)
      end

      it "allows hierarchy within max depth" do
        level1 = create(:item, item_type: :army)
        level2 = create(:item, item_type: :unit, parent: level1)
        level3 = build(:item, item_type: :model, parent: level2)

        expect(level3).to be_valid
      end

      it "prevents hierarchy exceeding max depth" do
        level1 = create(:item, item_type: :diorama)
        level2 = create(:item, item_type: :army, parent: level1)
        level3 = create(:item, item_type: :unit, parent: level2)
        level4 = build(:item, item_type: :model, parent: level3)

        expect(level4).not_to be_valid
        expect(level4.errors[:parent_id]).to include("maximum depth of 3 exceeded")
      end
    end

    describe "#cover_photo_belongs_to_item" do
      it "allows cover photo that belongs to the same item" do
        item = create(:item)
        photo = create(:photo, item: item)
        item.cover_photo = photo
        expect(item).to be_valid
      end

      it "prevents cover photo that belongs to different item when persisted" do
        item1 = create(:item)
        item2 = create(:item)
        photo = create(:photo, item: item1)
        item2.cover_photo = photo
        expect(item2).not_to be_valid
        expect(item2.errors[:cover_photo_id]).to include("must belong to the same item")
      end

      it "prevents cover photo that belongs to different item when new" do
        item1 = create(:item)
        photo = create(:photo, item: item1)
        item2 = build(:item, cover_photo: photo)
        expect(item2).not_to be_valid
        expect(item2.errors[:cover_photo_id]).to include("cannot use photo that belongs to another item")
      end
    end
  end

  describe "callbacks" do
    describe "#set_default_started_at" do
      it "sets started_at to current time if not set" do
        item = build(:item, started_at: nil)
        item.save
        expect(item.started_at).to be_present
      end
    end

    describe "#record_initial_status" do
      it "creates status history on create" do
        expect {
          create(:item)
        }.to change(ItemStatusHistory, :count).by(1)
      end
    end

    describe "#record_status_change" do
      it "creates status history on status change" do
        item = create(:item)
        expect {
          item.update(status: :assembled)
        }.to change(ItemStatusHistory, :count).by(1)
      end
    end
  end

  describe "methods" do
    describe "#status_position" do
      it "returns the numeric status value" do
        item = create(:item, status: :assembled)
        expect(item.status_position).to eq(100)
      end
    end

    describe "#update_cached_status" do
      context "with children" do
        it "calculates status from children" do
          parent = create(:item, :unit)
          child1 = create(:item, parent: parent, status: :assembled)
          child2 = create(:item, parent: parent, status: :primed)
          parent.update_cached_status
          expect(parent.cached_status).to eq(100)
        end
      end

      context "without children" do
        it "uses own status" do
          item = create(:item, status: :assembled)
          item.update_cached_status
          expect(item.cached_status).to eq(100)
        end
      end
    end

    describe "#update_parent_cached_status" do
      context "when item has no parent" do
        it "returns early without updating anything" do
          item = create(:item, parent_id: nil)
          expect(item.parent).to be_nil
          expect {
            item.update_parent_cached_status
          }.not_to raise_error
        end
      end

      context "when item has a parent" do
        let(:parent) { create(:item, :unit, status: :not_started, cached_status: 0) }
        let!(:child) { create(:item, parent: parent, status: :assembled) }

        it "does not save parent when cached_status does not change" do
          parent.update_cached_status
          parent.save!
          initial_cached_status = parent.reload.cached_status
          initial_updated_at = parent.updated_at

          parent.update_cached_status
          expect(parent.cached_status).to eq(initial_cached_status)

          allow(parent).to receive(:save!)
          child.update_parent_cached_status

          expect(parent).not_to have_received(:save!)
        end

        context "when StaleObjectError occurs" do
          it "retries up to 3 times then raises error" do
            call_count = 0
            allow(parent).to receive(:with_lock) do |&block|
              call_count += 1
              raise ActiveRecord::StaleObjectError.new(parent, :save)
            end
            allow(parent).to receive(:reload)

            expect {
              child.update_parent_cached_status
            }.to raise_error(ActiveRecord::StaleObjectError)

            expect(call_count).to eq(3)
            expect(parent).to have_received(:reload).exactly(2).times
          end
        end
      end
    end

    describe "callbacks for update_parent_cached_status" do
      context "after_save callback" do
        it "updates parent when child status changes" do
          parent = create(:item, :unit, status: :not_started, cached_status: 0)
          child = create(:item, parent: parent, status: :assembled)

          expect {
            child.update(status: :primed)
          }.to change { parent.reload.cached_status }.from(100).to(200)
        end

        it "updates parent when child cached_status changes" do
          army = create(:item, :army, status: :not_started, cached_status: 0)
          unit_child = create(:item, :unit, parent: army, status: :assembled)
          model_grandchild = create(:item, parent: unit_child, status: :scheduled)

          expect(army.reload.cached_status).to eq(50)

          model_grandchild.update(status: :primed)
          army.reload

          expect(army.cached_status).to eq(200)
        end

        it "does not update parent when status does not change" do
          parent = create(:item, :unit, status: :not_started, cached_status: 0)
          child = create(:item, parent: parent, status: :assembled)

          expect {
            child.update(name: "New Name")
          }.not_to change { parent.reload.cached_status }
        end
      end

      context "after_destroy callback" do
        it "updates parent when child is destroyed" do
          parent = create(:item, :unit, status: :not_started, cached_status: 0)
          child1 = create(:item, parent: parent, status: :assembled)
          child2 = create(:item, parent: parent, status: :primed)

          parent.update_cached_status
          parent.save!
          expect(parent.reload.cached_status).to eq(100)

          expect {
            child1.destroy
          }.to change { parent.reload.cached_status }.from(100).to(200)
        end

        it "updates parent cached_status when last child is destroyed" do
          parent = create(:item, :unit, status: :not_started, cached_status: 0)
          child = create(:item, parent: parent, status: :assembled)

          parent.update_cached_status
          parent.save!
          expect(parent.reload.cached_status).to eq(100)

          child.destroy
          parent.reload
          expect(parent.cached_status).to eq(0)
        end
      end
    end
  end

  describe "scopes" do
    let!(:root_item) { create(:item, :unit, parent_id: nil) }
    let!(:child_item) { create(:item, item_type: :model, parent: root_item) }

    describe ".root_items" do
      it "returns items without parent" do
        expect(Item.root_items).to include(root_item)
        expect(Item.root_items).not_to include(child_item)
      end
    end
  end
end
