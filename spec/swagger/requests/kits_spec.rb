# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Kits API", type: :request do
  path "/api/v1/kits" do
    get "List kits" do
      tags "Kits"
      produces "application/json"
      description "Get paginated list of kits"
      security [bearerAuth: []]

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number", example: 1
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (max 100)", example: 25
      parameter name: :user_id, in: :query, type: :integer, required: false, description: "Filter by user ID (admin only)", example: 1
      parameter name: :search, in: :query, type: :string, required: false, description: "Search by name", example: "space marine"
      parameter name: :global, in: :query, type: :boolean, required: false, description: "Filter global kits (user_id is null)", example: true
      parameter name: :sort, in: :query, type: :string, required: false, description: "Sort field", enum: ["name"], example: "name"
      parameter name: :order, in: :query, type: :string, required: false, description: "Sort order", enum: %w[asc desc], example: "asc"

      response "200", "Kits list" do
        schema type: :object,
               properties: {
                 data: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Kit" }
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
  end

  path "/api/v1/kits/{id}" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "Kit ID"

    get "Get kit" do
      tags "Kits"
      produces "application/json"
      description "Get kit by ID with user and kit_models"
      security [bearerAuth: []]

      response "200", "Kit found" do
        schema "$ref" => "#/components/schemas/Kit"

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

      response "404", "Kit not found" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 999 }
        let(:Authorization) { "Bearer token123" }
        run_test!
      end
    end
  end

  path "/api/v1/kits/{id}/models" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "Kit ID"

    get "Get kit models" do
      tags "Kits"
      produces "application/json"
      description "Get paginated list of kit models (KitModel) for specific kit"
      security [bearerAuth: []]

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number", example: 1
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (max 100)", example: 25

      response "200", "Kit models list" do
        schema type: :object,
               properties: {
                 data: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/KitModel" }
                 },
                 meta: { "$ref" => "#/components/schemas/PaginationMeta" }
               }

        let(:id) { 1 }
        let(:Authorization) { "Bearer token123" }
        let(:page) { 1 }
        let(:per_page) { 25 }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { nil }
        run_test!
      end

      response "404", "Kit not found" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 999 }
        let(:Authorization) { "Bearer token123" }
        run_test!
      end
    end
  end
end
