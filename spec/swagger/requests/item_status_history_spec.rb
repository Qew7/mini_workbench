# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Item Status History API", type: :request do
  path "/api/v1/items/{item_id}/status_history" do
    parameter name: :item_id, in: :path, type: :integer, required: true, description: "Item ID"

    get "List status history" do
      tags "Item Status History"
      produces "application/json"
      description "Get paginated list of status history for item"
      security [bearerAuth: []]

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number", example: 1
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (max 100)", example: 25
      parameter name: :status, in: :query, type: :integer, required: false, description: "Filter by status", example: 100
      parameter name: :changed_by_id, in: :query, type: :integer, required: false, description: "Filter by user who changed status", example: 1
      parameter name: :date_from, in: :query, type: :string, format: :"date-time", required: false, description: "Filter from date", example: "2026-01-01T00:00:00Z"
      parameter name: :date_to, in: :query, type: :string, format: :"date-time", required: false, description: "Filter to date", example: "2026-01-31T23:59:59Z"
      parameter name: :sort, in: :query, type: :string, required: false, description: "Sort field", enum: ["changed_at"], example: "changed_at"
      parameter name: :order, in: :query, type: :string, required: false, description: "Sort order", enum: %w[asc desc], example: "desc"

      response "200", "Status history list" do
        schema type: :object,
               properties: {
                 data: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/ItemStatusHistory" }
                 },
                 meta: { "$ref" => "#/components/schemas/PaginationMeta" }
               }

        let(:item_id) { 1 }
        let(:Authorization) { "Bearer token123" }
        let(:page) { 1 }
        let(:per_page) { 25 }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:item_id) { 1 }
        let(:Authorization) { nil }
        run_test!
      end

      response "403", "Forbidden" do
        schema "$ref" => "#/components/schemas/Error"

        let(:item_id) { 1 }
        let(:Authorization) { "Bearer other_user_token" }
        run_test!
      end
    end
  end

  path "/api/v1/items/{item_id}/status_history/{id}" do
    parameter name: :item_id, in: :path, type: :integer, required: true, description: "Item ID"
    parameter name: :id, in: :path, type: :integer, required: true, description: "Status History ID"

    get "Get status history record" do
      tags "Item Status History"
      produces "application/json"
      description "Get status history record by ID"
      security [bearerAuth: []]

      response "200", "Status history found" do
        schema "$ref" => "#/components/schemas/ItemStatusHistory"

        let(:item_id) { 1 }
        let(:id) { 1 }
        let(:Authorization) { "Bearer token123" }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:item_id) { 1 }
        let(:id) { 1 }
        let(:Authorization) { nil }
        run_test!
      end

      response "403", "Forbidden" do
        schema "$ref" => "#/components/schemas/Error"

        let(:item_id) { 1 }
        let(:id) { 1 }
        let(:Authorization) { "Bearer other_user_token" }
        run_test!
      end

      response "404", "Status history not found" do
        schema "$ref" => "#/components/schemas/Error"

        let(:item_id) { 1 }
        let(:id) { 999 }
        let(:Authorization) { "Bearer token123" }
        run_test!
      end
    end
  end
end
