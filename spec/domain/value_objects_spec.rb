require_relative '../spec_helper'
require_relative '../../lib/inventory/domain/value_objects/sku'
require_relative '../../lib/inventory/domain/value_objects/quantity'
require_relative '../../lib/inventory/domain/value_objects/location_code'

RSpec.describe 'Domain Value Objects' do
  describe Inventory::Domain::ValueObjects::SKU do
    it 'creates a valid SKU and normalizes to uppercase' do
      sku = described_class.new('prod-123')
      expect(sku.to_s).to eq('PROD-123')
    end

    it 'raises error for empty SKU' do
      expect { described_class.new('') }.to raise_error(ArgumentError, /cannot be empty/)
    end

    it 'raises error for invalid format' do
      expect { described_class.new('a') }.to raise_error(ArgumentError, /Invalid SKU format/)
    end

    it 'supports equality comparison' do
      sku1 = described_class.new('PROD-123')
      sku2 = described_class.new('prod-123')
      expect(sku1).to eq(sku2)
    end
  end

  describe Inventory::Domain::ValueObjects::Quantity do
    it 'creates valid non-negative quantity' do
      qty = described_class.new(10)
      expect(qty.value).to eq(10)
    end

    it 'raises error for negative quantity' do
      expect { described_class.new(-5) }.to raise_error(ArgumentError, /cannot be negative/)
    end

    it 'adds and subtracts quantities correctly' do
      q1 = described_class.new(10)
      q2 = q1.add(5)
      expect(q2.value).to eq(15)

      q3 = q2.subtract(8)
      expect(q3.value).to eq(7)
    end

    it 'raises error when subtracting more than available' do
      q = described_class.new(5)
      expect { q.subtract(10) }.to raise_error(ArgumentError, /Insufficient quantity/)
    end
  end

  describe Inventory::Domain::ValueObjects::LocationCode do
    it 'normalizes location code to uppercase' do
      loc = described_class.new('bod-a1-p2')
      expect(loc.to_s).to eq('BOD-A1-P2')
    end

    it 'raises error when empty' do
      expect { described_class.new('  ') }.to raise_error(ArgumentError, /cannot be empty/)
    end
  end
end
