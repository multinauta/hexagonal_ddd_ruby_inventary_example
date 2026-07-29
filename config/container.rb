require 'dry/container'
require 'dry/auto_inject'

module Inventory
  class Container
    extend Dry::Container::Mixin

    # Default registrations for IoC Container
    namespace 'repositories' do
      register('product_repository') do
        require 'inventory/infrastructure/repositories/postgres_product_repository'
        Infrastructure::Repositories::PostgresProductRepository.new
      end

      register('inventory_repository') do
        require 'inventory/infrastructure/repositories/postgres_inventory_repository'
        Infrastructure::Repositories::PostgresInventoryRepository.new
      end
    end

    namespace 'services' do
      register('domain_service') do
        require 'inventory/domain/services/inventory_domain_service'
        Domain::Services::InventoryDomainService.new
      end
    end
  end

  Import = Dry::AutoInject(Container)
end
