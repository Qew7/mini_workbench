# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Items API", type: :request do
  path "/api/v1/items" do
    get "List items" do
      tags "Items"
      produces "application/json"
      description "Get paginated list of user's items with filters and sorting"
      security [bearerAuth: []]

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number", example: 1
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (max 100)", example: 25
      parameter name: :item_type, in: :query, type: :string, required: false, description: "Filter by item type", enum: %w[model unit diorama army], example: "model"
      parameter name: :status, in: :query, type: :string, required: false, description: "Filter by status", example: "assembled"
      parameter name: :parent_id, in: :query, type: :integer, required: false, description: "Filter by parent ID", example: 1
      parameter name: :paint_id, in: :query, type: :integer, required: false, description: "Filter by paint ID", example: 1
      parameter name: :material_id, in: :query, type: :integer, required: false, description: "Filter by material ID", example: 1
      parameter name: :tag_id, in: :query, type: :integer, required: false, description: "Filter by tag ID", example: 1
      parameter name: :kit_id, in: :query, type: :integer, required: false, description: "Filter by kit ID", example: 1
      parameter name: :search, in: :query, type: :string, required: false, description: "Search by name", example: "marine"
      parameter name: :sort, in: :query, type: :string, required: false, description: "Sort field", enum: %w[created_at updated_at status name], example: "created_at"
      parameter name: :order, in: :query, type: :string, required: false, description: "Sort order", enum: %w[asc desc], example: "desc"

      response "200", "Items list" do
        schema type: :object,
               properties: {
                 data: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Item" }
                 },
                 meta: { "$ref" => "#/components/schemas/PaginationMeta" }
               }

        let(:Authorization) { "Bearer token123" }
        let(:page) { 1 }
        let(:per_page) { 25 }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"
        let(:Authorization) { nil }
        run_test!
      end
    end

    post "Create item" do
      tags "Items"
      consumes "application/json"
      produces "application/json"
      description "Create a new item"
      security [bearerAuth: []]

      parameter name: :item, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string, example: "Space Marine Squad" },
          item_type: { type: :string, enum: %w[model unit diorama army], example: "unit" },
          status: { type: :string, enum: %w[dropped on_hold not_started planned scheduled assembled primed base_coated shaded highlighted detailing weathering finishing completed], example: "not_started" },
          parent_id: { type: :integer, nullable: true, example: 1 },
          cover_photo_id: { type: :integer, nullable: true, example: 1 },
          notes: { type: :string, nullable: true, example: "My notes" },
          started_at: { type: :string, format: :"date-time", nullable: true },
          paint_ids: { type: :array, items: { type: :integer }, example: [1, 2, 3] },
          material_ids: { type: :array, items: { type: :integer }, example: [1, 2] },
          tag_ids: { type: :array, items: { type: :integer }, example: [1] },
          kit_ids: { type: :array, items: { type: :integer }, example: [1] }
        },
        required: %w[name item_type status]
      }

      response "201", "Item created" do
        schema "$ref" => "#/components/schemas/Item"

        let(:Authorization) { "Bearer token123" }
        let(:item) do
          {
            name: "New Model",
            item_type: "model",
            status: "not_started",
            paint_ids: [1, 2],
            material_ids: [1]
          }
        end
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:Authorization) { nil }
        let(:item) { { name: "New Model", item_type: "model", status: "not_started" } }
        run_test!
      end

      response "422", "Validation error" do
        schema "$ref" => "#/components/schemas/Error"

        let(:Authorization) { "Bearer token123" }
        let(:item) { { name: "" } }
        run_test!
      end
    end
  end

  path "/api/v1/items/{id}" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "Item ID"

    get "Get item" do
      tags "Items"
      produces "application/json"
      description "Get item by ID with all associations. Users can only access their own items, admins can access any."
      security [bearerAuth: []]

      response "200", "Item found" do
        schema "$ref" => "#/components/schemas/Item"

        let(:id) { 1 }
        let(:Authorization) { "Bearer token123" }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { nil }
        run_test!
      end

      response "403", "Forbidden" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { "Bearer other_user_token" }
        run_test!
      end

      response "404", "Item not found" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 999 }
        let(:Authorization) { "Bearer token123" }
        run_test!
      end
    end

    patch "Update item" do
      tags "Items"
      consumes "application/json"
      produces "application/json"
      description "Update item. Users can only update their own items."
      security [bearerAuth: []]

      parameter name: :item, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string, example: "Updated Name" },
          item_type: { type: :string, enum: %w[model unit diorama army] },
          status: { type: :string, enum: %w[dropped on_hold not_started planned scheduled assembled primed base_coated shaded highlighted detailing weathering finishing completed] },
          parent_id: { type: :integer, nullable: true },
          cover_photo_id: { type: :integer, nullable: true },
          notes: { type: :string, nullable: true },
          started_at: { type: :string, format: :"date-time", nullable: true },
          paint_ids: { type: :array, items: { type: :integer } },
          material_ids: { type: :array, items: { type: :integer } },
          tag_ids: { type: :array, items: { type: :integer } },
          kit_ids: { type: :array, items: { type: :integer } }
        }
      }

      response "200", "Item updated" do
        schema "$ref" => "#/components/schemas/Item"

        let(:id) { 1 }
        let(:Authorization) { "Bearer token123" }
        let(:item) { { name: "Updated Name" } }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { nil }
        let(:item) { { name: "Updated Name" } }
        run_test!
      end

      response "403", "Forbidden" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { "Bearer other_user_token" }
        let(:item) { { name: "Updated Name" } }
        run_test!
      end

      response "422", "Validation error" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { "Bearer token123" }
        let(:item) { { name: "" } }
        run_test!
      end
    end

    delete "Delete item" do
      tags "Items"
      produces "application/json"
      description "Delete item (soft delete). Users can only delete their own items."
      security [bearerAuth: []]

      response "204", "Item deleted" do
        let(:id) { 1 }
        let(:Authorization) { "Bearer token123" }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { nil }
        run_test!
      end

      response "403", "Forbidden" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { "Bearer other_user_token" }
        run_test!
      end
    end
  end

  path "/api/v1/items/{id}/status" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "Item ID"

    patch "Update item status" do
      tags "Items"
      consumes "application/json"
      produces "application/json"
      description "Update item status. Automatically creates a record in item_status_histories."
      security [bearerAuth: []]

      parameter name: :status_update, in: :body, schema: {
        type: :object,
        properties: {
          status: { type: :string, enum: %w[dropped on_hold not_started planned scheduled assembled primed base_coated shaded highlighted detailing weathering finishing completed], example: "assembled" }
        },
        required: %w[status]
      }

      response "200", "Status updated" do
        schema "$ref" => "#/components/schemas/Item"

        let(:id) { 1 }
        let(:Authorization) { "Bearer token123" }
        let(:status_update) { { status: "assembled" } }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { nil }
        let(:status_update) { { status: "assembled" } }
        run_test!
      end

      response "403", "Forbidden" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { "Bearer other_user_token" }
        let(:status_update) { { status: "assembled" } }
        run_test!
      end

      response "422", "Validation error" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { "Bearer token123" }
        let(:status_update) { { status: "invalid" } }
        run_test!
      end
    end
  end

  path "/api/v1/items/{id}/hierarchy" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "Item ID"

    get "Get item hierarchy" do
      tags "Items"
      produces "application/json"
      description "Get full hierarchy of item (item itself, all parents up the chain, and all children recursively down)"
      security [bearerAuth: []]

      response "200", "Hierarchy" do
        schema type: :object,
               properties: {
                 item: { "$ref" => "#/components/schemas/Item" },
                 parents: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Item" }
                 },
                 children: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Item" }
                 }
               }

        let(:id) { 1 }
        let(:Authorization) { "Bearer token123" }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { nil }
        run_test!
      end

      response "403", "Forbidden" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { "Bearer other_user_token" }
        run_test!
      end

      response "404", "Item not found" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 999 }
        let(:Authorization) { "Bearer token123" }
        run_test!
      end
    end
  end

  path "/api/v1/items/{id}/children" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "Item ID"

    get "Get item children" do
      tags "Items"
      produces "application/json"
      description "Get all children of item recursively (without the item itself and parents)"
      security [bearerAuth: []]

      response "200", "Children list" do
        schema type: :object,
               properties: {
                 data: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Item" }
                 }
               }

        let(:id) { 1 }
        let(:Authorization) { "Bearer token123" }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { nil }
        run_test!
      end

      response "403", "Forbidden" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { "Bearer other_user_token" }
        run_test!
      end
    end
  end

  path "/api/v1/items/{id}/move" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "Item ID"

    patch "Move item" do
      tags "Items"
      consumes "application/json"
      produces "application/json"
      description "Move item to another parent. Validates parent type and prevents circular references."
      security [bearerAuth: []]

      parameter name: :move, in: :body, schema: {
        type: :object,
        properties: {
          parent_id: { type: :integer, nullable: true, example: 2 }
        },
        required: %w[parent_id]
      }

      response "200", "Item moved" do
        schema "$ref" => "#/components/schemas/Item"

        let(:id) { 1 }
        let(:Authorization) { "Bearer token123" }
        let(:move) { { parent_id: 2 } }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { nil }
        let(:move) { { parent_id: 2 } }
        run_test!
      end

      response "403", "Forbidden" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { "Bearer other_user_token" }
        let(:move) { { parent_id: 2 } }
        run_test!
      end

      response "422", "Validation error" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { "Bearer token123" }
        let(:move) { { parent_id: 1 } }
        run_test!
      end
    end
  end

  path "/api/v1/items/statistics" do
    get "Get items statistics" do
      tags "Items"
      produces "application/json"
      description "Get statistics for user's items (count by status, type, creation dates)"
      security [bearerAuth: []]

      response "200", "Statistics" do
        schema type: :object,
               properties: {
                 total_items: { type: :integer, example: 50 },
                 by_status: {
                   type: :object,
                   additionalProperties: { type: :integer }
                 },
                 by_type: {
                   type: :object,
                   additionalProperties: { type: :integer }
                 },
                 by_created_at: {
                   type: :object,
                   additionalProperties: { type: :integer }
                 }
               }

        let(:Authorization) { "Bearer token123" }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:Authorization) { nil }
        run_test!
      end
    end
  end

  path "/api/v1/items/batch_status" do
    post "Batch update status" do
      tags "Items"
      consumes "application/json"
      produces "application/json"
      description "Update status for multiple items at once. Users can only update their own items."
      security [bearerAuth: []]

      parameter name: :batch_update, in: :body, schema: {
        type: :object,
        properties: {
          item_ids: { type: :array, items: { type: :integer }, example: [1, 2, 3] },
          status: { type: :string, enum: %w[dropped on_hold not_started planned scheduled assembled primed base_coated shaded highlighted detailing weathering finishing completed], example: "assembled" }
        },
        required: %w[item_ids status]
      }

      response "200", "Status updated" do
        schema type: :object,
               properties: {
                 updated_count: { type: :integer, example: 3 },
                 items: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Item" }
                 }
               }

        let(:Authorization) { "Bearer token123" }
        let(:batch_update) { { item_ids: [1, 2, 3], status: "assembled" } }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:Authorization) { nil }
        let(:batch_update) { { item_ids: [1, 2, 3], status: "assembled" } }
        run_test!
      end

      response "422", "Validation error" do
        schema "$ref" => "#/components/schemas/Error"

        let(:Authorization) { "Bearer token123" }
        let(:batch_update) { { item_ids: [], status: "invalid" } }
        run_test!
      end
    end
  end

  path "/api/v1/items/by_status/{status}" do
    parameter name: :status, in: :path, type: :string, required: true, description: "Status", enum: %w[dropped on_hold not_started planned scheduled assembled primed base_coated shaded highlighted detailing weathering finishing completed]

    get "Get items by status" do
      tags "Items"
      produces "application/json"
      description "Get paginated list of items with specific status"
      security [bearerAuth: []]

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number", example: 1
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (max 100)", example: 25

      response "200", "Items list" do
        schema type: :object,
               properties: {
                 data: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Item" }
                 },
                 meta: { "$ref" => "#/components/schemas/PaginationMeta" }
               }

        let(:status) { "assembled" }
        let(:Authorization) { "Bearer token123" }
        let(:page) { 1 }
        let(:per_page) { 25 }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:status) { "assembled" }
        let(:Authorization) { nil }
        run_test!
      end
    end
  end

  path "/api/v1/items/recent" do
    get "Get recent items" do
      tags "Items"
      produces "application/json"
      description "Get recently created or updated items"
      security [bearerAuth: []]

      parameter name: :days, in: :query, type: :integer, required: false, description: "Number of days", example: 7
      parameter name: :type, in: :query, type: :string, required: false, description: "Filter by created or updated", enum: %w[created updated], example: "updated"

      response "200", "Recent items" do
        schema type: :object,
               properties: {
                 data: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Item" }
                 }
               }

        let(:Authorization) { "Bearer token123" }
        let(:days) { 7 }
        let(:type) { "updated" }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:Authorization) { nil }
        run_test!
      end
    end
  end
end
