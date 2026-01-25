# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Users API", type: :request do
  path "/api/v1/users" do
    get "List users" do
      tags "Users"
      produces "application/json"
      description "Get paginated list of users (admin only)"
      security [bearerAuth: []]

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number", example: 1
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (max 100)", example: 25
      parameter name: :search, in: :query, type: :string, required: false, description: "Search by name or email", example: "john"
      parameter name: :admin, in: :query, type: :boolean, required: false, description: "Filter by admin status", example: true

      response "200", "Users list" do
        schema type: :object,
               properties: {
                 data: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/User" }
                 },
                 meta: { "$ref" => "#/components/schemas/PaginationMeta" }
               }

        let(:Authorization) { "Bearer admin_token" }
        let(:page) { 1 }
        let(:per_page) { 25 }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"
        let(:Authorization) { nil }
        run_test!
      end

      response "403", "Forbidden" do
        schema "$ref" => "#/components/schemas/Error"
        let(:Authorization) { "Bearer user_token" }
        run_test!
      end
    end

    post "Create user" do
      tags "Users"
      consumes "application/json"
      produces "application/json"
      description "Register a new user"

      parameter name: :user, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string, example: "user@example.com" },
          first_name: { type: :string, example: "John" },
          last_name: { type: :string, example: "Doe" },
          telegram_handle: { type: :string, example: "@johndoe" },
          telegram_id: { type: :integer, example: 123456789 },
          timezone: { type: :string, example: "UTC" },
          locale: { type: :string, example: "en", enum: %w[en ru] }
        },
        required: %w[email]
      }

      response "201", "User created" do
        schema "$ref" => "#/components/schemas/User"

        let(:user) do
          {
            email: "newuser@example.com",
            first_name: "Jane",
            last_name: "Smith",
            timezone: "UTC",
            locale: "en"
          }
        end
        run_test!
      end

      response "422", "Validation error" do
        schema "$ref" => "#/components/schemas/Error"

        let(:user) { { email: "invalid" } }
        run_test!
      end
    end
  end

  path "/api/v1/users/{id}" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "User ID"

    get "Get user" do
      tags "Users"
      produces "application/json"
      description "Get user profile by ID. Admins can access any user, regular users can only access their own profile."
      security [bearerAuth: []]

      response "200", "User found" do
        schema "$ref" => "#/components/schemas/User"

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

        let(:id) { 2 }
        let(:Authorization) { "Bearer user_token" }
        run_test!
      end

      response "404", "User not found" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 999 }
        let(:Authorization) { "Bearer admin_token" }
        run_test!
      end
    end

    patch "Update user" do
      tags "Users"
      consumes "application/json"
      produces "application/json"
      description "Update user profile. Users can only update their own profile."
      security [bearerAuth: []]

      parameter name: :user, in: :body, schema: {
        type: :object,
        properties: {
          first_name: { type: :string, example: "John" },
          last_name: { type: :string, example: "Doe" },
          email: { type: :string, example: "user@example.com" },
          telegram_handle: { type: :string, example: "@johndoe" },
          telegram_id: { type: :integer, example: 123456789 },
          timezone: { type: :string, example: "UTC" },
          locale: { type: :string, example: "en", enum: %w[en ru] }
        }
      }

      response "200", "User updated" do
        schema "$ref" => "#/components/schemas/User"

        let(:id) { 1 }
        let(:Authorization) { "Bearer token123" }
        let(:user) { { first_name: "Updated Name" } }
        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { nil }
        let(:user) { { first_name: "Updated Name" } }
        run_test!
      end

      response "403", "Forbidden" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 2 }
        let(:Authorization) { "Bearer user_token" }
        let(:user) { { first_name: "Updated Name" } }
        run_test!
      end

      response "422", "Validation error" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 1 }
        let(:Authorization) { "Bearer token123" }
        let(:user) { { email: "invalid" } }
        run_test!
      end
    end

    delete "Delete user" do
      tags "Users"
      produces "application/json"
      description "Delete user (soft delete). Admin only."
      security [bearerAuth: []]

      response "204", "User deleted" do
        let(:id) { 1 }
        let(:Authorization) { "Bearer admin_token" }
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
        let(:Authorization) { "Bearer user_token" }
        run_test!
      end
    end
  end

  path "/api/v1/users/{id}/items" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "User ID"

    get "Get user items" do
      tags "Users"
      produces "application/json"
      description "Get paginated list of user's items. Admins can access any user's items, regular users can only access their own."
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

      response "403", "Forbidden" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 2 }
        let(:Authorization) { "Bearer user_token" }
        run_test!
      end
    end
  end

  path "/api/v1/users/{id}/statistics" do
    parameter name: :id, in: :path, type: :integer, required: true, description: "User ID"

    get "Get user statistics" do
      tags "Users"
      produces "application/json"
      description "Get user statistics (items count by status, type, etc.)"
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

        let(:id) { 2 }
        let(:Authorization) { "Bearer user_token" }
        run_test!
      end
    end
  end
end
