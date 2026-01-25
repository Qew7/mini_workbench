# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Photos API", type: :request do
  path "/api/v1/items/{item_id}/photos" do
    parameter name: :item_id, in: :path, type: :integer, required: true, description: "Item ID"

    post "Upload photo" do
      tags "Photos"
      consumes "multipart/form-data"
      produces "application/json"
      description "Upload photo for item. Validates image format (PNG, JPEG, JPG, GIF)."
      security [bearerAuth: []]

      parameter name: :image, in: :formData, type: :file, required: true, description: "Image file"
      parameter name: :status_key, in: :formData, type: :string, required: false, description: "Status key for photo", example: "assembled"

      response "201", "Photo uploaded" do
        schema "$ref" => "#/components/schemas/Photo"

        let(:item_id) { 1 }
        let(:Authorization) { "Bearer token123" }
        let(:image) { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/test_image.jpg"), "image/jpeg") }
        let(:status_key) { "assembled" }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:item_id) { 1 }
        let(:Authorization) { nil }
        let(:image) { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/test_image.jpg"), "image/jpeg") }
        run_test!
      end

      response "403", "Forbidden" do
        schema "$ref" => "#/components/schemas/Error"

        let(:item_id) { 1 }
        let(:Authorization) { "Bearer other_user_token" }
        let(:image) { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/test_image.jpg"), "image/jpeg") }
        run_test!
      end

      response "422", "Validation error" do
        schema "$ref" => "#/components/schemas/Error"

        let(:item_id) { 1 }
        let(:Authorization) { "Bearer token123" }
        let(:image) { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/test_file.txt"), "text/plain") }
        run_test!
      end
    end

    get "List photos" do
      tags "Photos"
      produces "application/json"
      description "Get paginated list of item photos"
      security [bearerAuth: []]

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number", example: 1
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (max 100)", example: 25
      parameter name: :status_key, in: :query, type: :string, required: false, description: "Filter by status key", example: "assembled"

      response "200", "Photos list" do
        schema type: :object,
               properties: {
                 data: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Photo" }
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

  path "/api/v1/photos/{id}" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "Photo ID"

    get "Get photo" do
      tags "Photos"
      produces "application/json"
      description "Get photo by ID"
      security [bearerAuth: []]

      response "200", "Photo found" do
        schema "$ref" => "#/components/schemas/Photo"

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

      response "404", "Photo not found" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 999 }
        let(:Authorization) { "Bearer token123" }
        run_test!
      end
    end

    delete "Delete photo" do
      tags "Photos"
      produces "application/json"
      description "Delete photo. Users can only delete photos of their own items."
      security [bearerAuth: []]

      response "204", "Photo deleted" do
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

  path "/api/v1/photos/{id}/set_cover" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "Photo ID"

    patch "Set cover photo" do
      tags "Photos"
      produces "application/json"
      description "Set photo as cover photo for item. Users can only set cover photos for their own items."
      security [bearerAuth: []]

      response "200", "Cover photo set" do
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

      response "404", "Photo not found" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 999 }
        let(:Authorization) { "Bearer token123" }
        run_test!
      end
    end
  end
end
