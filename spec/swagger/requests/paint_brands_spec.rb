# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Paint Brands API", type: :request do
  path "/api/v1/paint_brands" do
    get "List paint brands" do
      tags "Paint Brands"
      produces "application/json"
      description "Get paginated list of paint brands"

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number", example: 1
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (max 100)", example: 25
      parameter name: :include_paints, in: :query, type: :boolean, required: false, description: "Include paints in response", example: true
      parameter name: :sort, in: :query, type: :string, required: false, description: "Sort field", enum: ["name"], example: "name"
      parameter name: :order, in: :query, type: :string, required: false, description: "Sort order", enum: %w[asc desc], example: "asc"

      response "200", "Paint brands list" do
        schema type: :object,
               properties: {
                 data: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/PaintBrand" }
                 },
                 meta: { "$ref" => "#/components/schemas/PaginationMeta" }
               }

        let(:page) { 1 }
        let(:per_page) { 25 }
        run_test!
      end
    end
  end

  path "/api/v1/paint_brands/{id}" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "Paint Brand ID"

    get "Get paint brand" do
      tags "Paint Brands"
      produces "application/json"
      description "Get paint brand by ID with paints"

      response "200", "Paint brand found" do
        schema "$ref" => "#/components/schemas/PaintBrand"

        let(:id) { 1 }
        run_test!
      end

      response "404", "Paint brand not found" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 999 }
        run_test!
      end
    end
  end
end
