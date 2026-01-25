# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Authentication API", type: :request do
  path "/api/v1/auth/login" do
    post "Login user" do
      tags "Authentication"
      consumes "application/json"
      produces "application/json"
      description "Authenticate user and return access token"

      parameter name: :credentials, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string, example: "user@example.com" },
          password: { type: :string, example: "password123" }
        },
        required: %w[email password]
      }

      response "200", "Login successful" do
        schema type: :object,
               properties: {
                 token: { type: :string, example: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..." },
                 user: { "$ref" => "#/components/schemas/User" }
               }

        let(:credentials) { { email: "user@example.com", password: "password123" } }
        run_test!
      end

      response "401", "Invalid credentials" do
        schema "$ref" => "#/components/schemas/Error"

        let(:credentials) { { email: "user@example.com", password: "wrong" } }
        run_test!
      end
    end
  end

  path "/api/v1/auth/logout" do
    post "Logout user" do
      tags "Authentication"
      consumes "application/json"
      produces "application/json"
      description "Logout current user and invalidate token"
      security [bearerAuth: []]

      response "200", "Logout successful" do
        schema type: :object,
               properties: {
                 message: { type: :string, example: "Successfully logged out" }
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

  path "/api/v1/auth/refresh" do
    post "Refresh token" do
      tags "Authentication"
      consumes "application/json"
      produces "application/json"
      description "Refresh access token using refresh token"
      security [bearerAuth: []]

      parameter name: :refresh_token, in: :body, schema: {
        type: :object,
        properties: {
          refresh_token: { type: :string, example: "refresh_token_here" }
        },
        required: %w[refresh_token]
      }

      response "200", "Token refreshed successfully" do
        schema type: :object,
               properties: {
                 token: { type: :string, example: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..." },
                 refresh_token: { type: :string, example: "new_refresh_token" }
               }

        let(:Authorization) { "Bearer token123" }
        let(:refresh_token) { { refresh_token: "refresh_token_here" } }
        run_test!
      end

      response "401", "Invalid refresh token" do
        schema "$ref" => "#/components/schemas/Error"

        let(:Authorization) { "Bearer token123" }
        let(:refresh_token) { { refresh_token: "invalid" } }
        run_test!
      end
    end
  end

  path "/api/v1/auth/me" do
    get "Get current user" do
      tags "Authentication"
      produces "application/json"
      description "Get current authenticated user information"
      security [bearerAuth: []]

      response "200", "User information" do
        schema "$ref" => "#/components/schemas/User"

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
end
