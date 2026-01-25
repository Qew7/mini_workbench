# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Tags API", type: :request do
  path "/api/v1/tags" do
    get "List tags" do
      tags "Tags"
      produces "application/json"
      description "Get paginated list of tags"

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number", example: 1
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (max 100)", example: 25
      parameter name: :search, in: :query, type: :string, required: false, description: "Search by name", example: "warhammer"
      parameter name: :sort, in: :query, type: :string, required: false, description: "Sort field", enum: ["name"], example: "name"
      parameter name: :order, in: :query, type: :string, required: false, description: "Sort order", enum: %w[asc desc], example: "asc"

      response "200", "Tags list" do
        schema type: :object,
               properties: {
                 data: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Tag" }
                 },
                 meta: { "$ref" => "#/components/schemas/PaginationMeta" }
               }

        let(:page) { 1 }
        let(:per_page) { 25 }
        run_test!
      end
    end
  end

  path "/api/v1/tags/{id}" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "Tag ID"

    get "Get tag" do
      tags "Tags"
      produces "application/json"
      description "Get tag by ID"

      response "200", "Tag found" do
        schema "$ref" => "#/components/schemas/Tag"

        let(:id) { 1 }
        run_test!
      end

      response "404", "Tag not found" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 999 }
        run_test!
      end
    end
  end
end
