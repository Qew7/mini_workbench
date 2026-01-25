# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Statuses API", type: :request do
  path "/api/v1/statuses" do
    get "List statuses" do
      tags "Statuses"
      produces "application/json"
      description "Get list of all possible item statuses (no pagination)"

      response "200", "Statuses list" do
        schema type: :object,
               properties: {
                 data: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Status" }
                 }
               }

        run_test!
      end
    end
  end
end
