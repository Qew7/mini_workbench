# frozen_string_literal: true

Rswag::Ui.configure do |c|
  # List the Swagger endpoints that should be exposed to the UI.
  # The first endpoint is used as the default.
  c.openapi_endpoint "/api-docs/v1/swagger.yaml", "API V1 Docs"
end
