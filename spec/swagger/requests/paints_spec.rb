# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Paints API", type: :request do
  path "/api/v1/paints" do
    get "List paints" do
      tags "Paints"
      produces "application/json"
      description "Get paginated list of paints"

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number", example: 1
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (max 100)", example: 25
      parameter name: :brand_id, in: :query, type: :integer, required: false, description: "Filter by brand ID", example: 1
      parameter name: :paint_type, in: :query, type: :integer, required: false, description: "Filter by paint type", example: 0
      parameter name: :search, in: :query, type: :string, required: false, description: "Search by name", example: "red"
      parameter name: :sort, in: :query, type: :string, required: false, description: "Sort field", enum: %w[name brand_id], example: "name"
      parameter name: :order, in: :query, type: :string, required: false, description: "Sort order", enum: %w[asc desc], example: "asc"

      response "200", "Paints list" do
        schema type: :object,
               properties: {
                 data: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Paint" }
                 },
                 meta: { "$ref" => "#/components/schemas/PaginationMeta" }
               }

        let(:page) { 1 }
        let(:per_page) { 25 }
        run_test!
      end
    end
  end

  path "/api/v1/paints/{id}" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "Paint ID"

    get "Get paint" do
      tags "Paints"
      produces "application/json"
      description "Get paint by ID"

      response "200", "Paint found" do
        schema "$ref" => "#/components/schemas/Paint"

        let(:id) { 1 }
        run_test!
      end

      response "404", "Paint not found" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 999 }
        run_test!
      end
    end
  end

  path "/api/v1/paints/by_brand/{brand_id}" do
    parameter name: :brand_id, in: :path, type: :integer, required: true, description: "Brand ID"

    get "Get paints by brand" do
      tags "Paints"
      produces "application/json"
      description "Get paginated list of paints for specific brand"

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number", example: 1
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (max 100)", example: 25

      response "200", "Paints list" do
        schema type: :object,
               properties: {
                 data: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Paint" }
                 },
                 meta: { "$ref" => "#/components/schemas/PaginationMeta" }
               }

        let(:brand_id) { 1 }
        let(:page) { 1 }
        let(:per_page) { 25 }
        run_test!
      end

      response "404", "Brand not found" do
        schema "$ref" => "#/components/schemas/Error"

        let(:brand_id) { 999 }
        run_test!
      end
    end
  end
end
