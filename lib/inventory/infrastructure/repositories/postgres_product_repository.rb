require_relative '../../../../config/database'
require_relative '../../domain/ports/product_repository_port'
require_relative '../../domain/entities/product'

module Inventory
  module Infrastructure
    module Repositories
      class PostgresProductRepository < Domain::Ports::ProductRepositoryPort
        def db
          Database.db
        end

        def dataset
          db[:products]
        end

        def save(product)
          row = dataset.where(sku: product.sku.to_s).first

          if row
            dataset.where(id: row[:id]).update(
              name: product.name,
              description: product.description,
              updated_at: Time.now
            )
            find_by_sku(product.sku.to_s)
          else
            id = dataset.insert(
              sku: product.sku.to_s,
              name: product.name,
              description: product.description,
              created_at: product.created_at || Time.now,
              updated_at: Time.now
            )
            Domain::Entities::Product.new(
              id: id,
              sku: product.sku,
              name: product.name,
              description: product.description,
              created_at: product.created_at || Time.now
            )
          end
        end

        def find_by_sku(sku)
          sku_str = sku.to_s.strip.upcase
          row = dataset.where(sku: sku_str).first
          return nil unless row

          map_to_entity(row)
        end

        def all
          dataset.all.map { |row| map_to_entity(row) }
        end

        private

        def map_to_entity(row)
          Domain::Entities::Product.new(
            id: row[:id],
            sku: row[:sku],
            name: row[:name],
            description: row[:description],
            created_at: row[:created_at]
          )
        end
      end
    end
  end
end
