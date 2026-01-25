# frozen_string_literal: true

require "rails_helper"

RSpec.configure do |config|
  # Specify a root folder where Swagger JSON files are generated
  # NOTE: If you're using the rswag-api to serve API descriptions, you'll need
  # to ensure that it's configured to serve Swagger from the same folder
  config.openapi_root = Rails.root.join("swagger").to_s

  # Define one or more Swagger documents and provide global metadata for each one
  # When you run the 'rswag:specs:swaggerize' rake task, the complete Swagger will
  # be generated at the provided relative path under openapi_root
  # NOTE: If you're using the rswag-api middleware to serve API descriptions, you'll need
  # to ensure that it's configured to serve Swagger from the same folder
  config.openapi_specs = {
    "v1/swagger.yaml" => {
      openapi: "3.0.1",
      info: {
        title: "Mini Workbench API V1",
        version: "v1",
        description: "API для управления моделями, красками, материалами и другими ресурсами"
      },
      paths: {},
      servers: [
        {
          url: "http://localhost:3000",
          variables: {
            defaultHost: {
              default: "localhost:3000"
            }
          }
        }
      ],
      components: {
        securitySchemes: {
          bearerAuth: {
            type: :http,
            scheme: :bearer,
            bearerFormat: "JWT"
          }
        },
        schemas: {
          Error: {
            type: :object,
            properties: {
              errors: {
                type: :array,
                items: {
                  type: :object,
                  properties: {
                    field: { type: :string },
                    message: { type: :string }
                  }
                }
              }
            }
          },
          PaginationMeta: {
            type: :object,
            properties: {
              current_page: { type: :integer, example: 1 },
              per_page: { type: :integer, example: 25 },
              total_pages: { type: :integer, example: 5 },
              total_count: { type: :integer, example: 120 }
            }
          },
          User: {
            type: :object,
            properties: {
              id: { type: :integer },
              email: { type: :string },
              first_name: { type: :string, nullable: true },
              last_name: { type: :string, nullable: true },
              telegram_handle: { type: :string, nullable: true },
              telegram_id: { type: :integer, nullable: true },
              timezone: { type: :string, example: "UTC" },
              locale: { type: :string, example: "en" },
              admin: { type: :boolean },
              created_at: { type: :string, format: :"date-time" },
              updated_at: { type: :string, format: :"date-time" }
            }
          },
          Item: {
            type: :object,
            properties: {
              id: { type: :integer },
              name: { type: :string },
              item_type: { type: :string, enum: %w[model unit diorama army] },
              status: { type: :string, enum: %w[dropped on_hold not_started planned scheduled assembled primed base_coated shaded highlighted detailing weathering finishing completed] },
              parent_id: { type: :integer, nullable: true },
              cover_photo_id: { type: :integer, nullable: true },
              notes: { type: :string, nullable: true },
              started_at: { type: :string, format: :"date-time", nullable: true },
              cached_status: { type: :integer },
              user_id: { type: :integer },
              created_at: { type: :string, format: :"date-time" },
              updated_at: { type: :string, format: :"date-time" },
              paints: {
                type: :array,
                items: { "$ref" => "#/components/schemas/Paint" }
              },
              materials: {
                type: :array,
                items: { "$ref" => "#/components/schemas/Material" }
              },
              tags: {
                type: :array,
                items: { "$ref" => "#/components/schemas/Tag" }
              },
              kits: {
                type: :array,
                items: { "$ref" => "#/components/schemas/Kit" }
              },
              photos: {
                type: :array,
                items: { "$ref" => "#/components/schemas/Photo" }
              },
              parent: { "$ref" => "#/components/schemas/Item" },
              children: {
                type: :array,
                items: { "$ref" => "#/components/schemas/Item" }
              }
            }
          },
          Paint: {
            type: :object,
            properties: {
              id: { type: :integer },
              name: { type: :string },
              brand_id: { type: :integer },
              paint_type: { type: :integer },
              hex_color: { type: :string, nullable: true },
              line: { type: :string, nullable: true },
              created_at: { type: :string, format: :"date-time" },
              updated_at: { type: :string, format: :"date-time" },
              brand: { "$ref" => "#/components/schemas/PaintBrand" }
            }
          },
          PaintBrand: {
            type: :object,
            properties: {
              id: { type: :integer },
              name: { type: :string },
              created_at: { type: :string, format: :"date-time" },
              updated_at: { type: :string, format: :"date-time" },
              paints: {
                type: :array,
                items: { "$ref" => "#/components/schemas/Paint" }
              }
            }
          },
          Material: {
            type: :object,
            properties: {
              id: { type: :integer },
              name: { type: :string },
              created_at: { type: :string, format: :"date-time" },
              updated_at: { type: :string, format: :"date-time" }
            }
          },
          Tag: {
            type: :object,
            properties: {
              id: { type: :integer },
              name: { type: :string },
              created_at: { type: :string, format: :"date-time" },
              updated_at: { type: :string, format: :"date-time" }
            }
          },
          Kit: {
            type: :object,
            properties: {
              id: { type: :integer },
              name: { type: :string },
              display_name: { type: :string, nullable: true },
              notes: { type: :string, nullable: true },
              user_id: { type: :integer, nullable: true },
              created_at: { type: :string, format: :"date-time" },
              updated_at: { type: :string, format: :"date-time" },
              user: { "$ref" => "#/components/schemas/User" },
              kit_models: {
                type: :array,
                items: { "$ref" => "#/components/schemas/KitModel" }
              }
            }
          },
          KitModel: {
            type: :object,
            properties: {
              id: { type: :integer },
              name: { type: :string },
              kit_id: { type: :integer },
              created_at: { type: :string, format: :"date-time" },
              updated_at: { type: :string, format: :"date-time" }
            }
          },
          Photo: {
            type: :object,
            properties: {
              id: { type: :integer },
              item_id: { type: :integer },
              status_key: { type: :string, nullable: true },
              image_url: { type: :string },
              created_at: { type: :string, format: :"date-time" },
              updated_at: { type: :string, format: :"date-time" }
            }
          },
          ItemStatusHistory: {
            type: :object,
            properties: {
              id: { type: :integer },
              item_id: { type: :integer },
              old_status: { type: :integer, nullable: true },
              new_status: { type: :integer },
              changed_at: { type: :string, format: :"date-time" },
              changed_by_id: { type: :integer, nullable: true },
              created_at: { type: :string, format: :"date-time" },
              updated_at: { type: :string, format: :"date-time" },
              changed_by: { "$ref" => "#/components/schemas/User" }
            }
          },
          Status: {
            type: :object,
            properties: {
              key: { type: :string },
              value: { type: :integer },
              description: { type: :string, nullable: true }
            }
          }
        }
      }
    }
  }

  # Specify the format of the output Swagger file when running 'rswag:specs:swaggerize'.
  # The openapi_specs configuration option has the filename including format in
  # the key, this may want to be changed to avoid putting yaml in json files.
  # Defaults to json. Accepts ':json' and ':yaml'.
  config.openapi_format = :yaml
end
