# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Materials API", type: :request do
  path "/api/v1/materials" do
    get "List materials" do
      tags "Materials"
      produces "application/json"
      description "Get paginated list of materials"

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number", example: 1
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (max 100)", example: 25
      parameter name: :search, in: :query, type: :string, required: false, description: "Search by name", example: "plastic"
      parameter name: :sort, in: :query, type: :string, required: false, description: "Sort field", enum: ["name"], example: "name"
      parameter name: :order, in: :query, type: :string, required: false, description: "Sort order", enum: %w[asc desc], example: "asc"

      response "200", "Materials list" do
        schema type: :object,
               properties: {
                 data: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Material" }
                 },
                 meta: { "$ref" => "#/components/schemas/PaginationMeta" }
               }

        let(:page) { 1 }
        let(:per_page) { 25 }
        run_test!
      end
    end
  end

  path "/api/v1/materials/{id}" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "Material ID"

    get "Get material" do
      tags "Materials"
      produces "application/json"
      description "Get material by ID"

      response "200", "Material found" do
        schema "$ref" => "#/components/schemas/Material"

        let(:id) { 1 }
        run_test!
      end

      response "404", "Material not found" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 999 }
        run_test!
      end
    end
  end
end
