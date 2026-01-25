# frozen_string_literal: true

namespace :rswag do
  namespace :specs do
    desc "Generate Swagger documentation from specs in spec/swagger/requests/"
    task swaggerize: :environment do
      sh "bundle exec rspec spec/swagger/requests/ --format Rswag::Specs::SwaggerFormatter --dry-run --order defined"
    end
  end
end
