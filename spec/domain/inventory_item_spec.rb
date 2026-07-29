require_relative '../spec_helper'
require_relative '../../lib/inventory/domain/entities/inventory_item'

RSpec.describe Inventory::Domain::Entities::InventoryItem do
  subject(:item) do
    described_class.new(
      sku: 'SKU-TEST-001',
      location_code: 'LOC-A1',
      quantity: 20,
      reserved_quantity: 5
    )
  end

  it 'calculates available quantity correctly' do
    expect(item.available_quantity.value).to eq(15)
  end

  it 'adds stock successfully' do
    item.add_stock(10)
    expect(item.quantity.value).to eq(30)
    expect(item.available_quantity.value).to eq(25)
  end

  it 'removes stock successfully' do
    item.remove_stock(10)
    expect(item.quantity.value).to eq(10)
    expect(item.available_quantity.value).to eq(5)
  end

  it 'raises error when removing more than available stock' do
    expect { item.remove_stock(16) }.to raise_error(ArgumentError, /Cannot remove 16 items. Only 15 available./)
  end
end
