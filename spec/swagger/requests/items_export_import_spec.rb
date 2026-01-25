# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Items Export/Import API", type: :request do
  path "/api/v1/items/export" do
    get "Export items" do
      tags "Items"
      produces "application/json"
      description "Export all user's items in JSON format with all associations"
      security [bearerAuth: []]

      response "200", "Export successful" do
        schema type: :object,
               properties: {
                 items: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Item" }
                 },
                 exported_at: { type: :string, format: :"date-time" },
                 user_id: { type: :integer }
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

  path "/api/v1/items/import" do
    post "Import items" do
      tags "Items"
      consumes "application/json"
      produces "application/json"
      description "Import items (bulk create). Validates all records before creating."
      security [bearerAuth: []]

      parameter name: :import_data, in: :body, schema: {
        type: :object,
        properties: {
          items: {
            type: :array,
            items: {
              type: :object,
              properties: {
                name: { type: :string, example: "Space Marine Squad" },
                item_type: { type: :string, enum: %w[model unit diorama army], example: "unit" },
                status: { type: :string, enum: %w[dropped on_hold not_started planned scheduled assembled primed base_coated shaded highlighted detailing weathering finishing completed], example: "not_started" },
                parent_id: { type: :integer, nullable: true },
                cover_photo_id: { type: :integer, nullable: true },
                notes: { type: :string, nullable: true },
                started_at: { type: :string, format: :"date-time", nullable: true },
                paint_ids: { type: :array, items: { type: :integer } },
                material_ids: { type: :array, items: { type: :integer } },
                tag_ids: { type: :array, items: { type: :integer } },
                kit_ids: { type: :array, items: { type: :integer } }
              },
              required: %w[name item_type status]
            }
          }
        },
        required: %w[items]
      }

      response "201", "Import successful" do
        schema type: :object,
               properties: {
                 created_count: { type: :integer, example: 10 },
                 failed_count: { type: :integer, example: 0 },
                 items: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Item" }
                 },
                 errors: {
                   type: :array,
                   items: {
                     type: :object,
                     properties: {
                       index: { type: :integer },
                       errors: {
                         type: :array,
                         items: {
                           type: :object,
                           properties: {
                             field: { type: :string },
                             message: { type: :string }
                           }
                         }
                       }
                     }
                   }
                 }
               }

        let(:Authorization) { "Bearer token123" }
        let(:import_data) do
          {
            items: [
              {
                name: "Item 1",
                item_type: "model",
                status: "not_started"
              },
              {
                name: "Item 2",
                item_type: "unit",
                status: "assembled"
              }
            ]
          }
        end
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:Authorization) { nil }
        let(:import_data) { { items: [] } }
        run_test!
      end

      response "422", "Validation error" do
        schema "$ref" => "#/components/schemas/Error"

        let(:Authorization) { "Bearer token123" }
        let(:import_data) do
          {
            items: [
              {
                name: "",
                item_type: "model",
                status: "not_started"
              }
            ]
          }
        end
        run_test!
      end
    end
  end
end
