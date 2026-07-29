Sequel.migration do
  change do
    create_table(:inventory_items) do
      primary_key :id
      String :sku, null: false, index: true
      String :location_code, null: false
      Integer :quantity, null: false, default: 0
      Integer :reserved_quantity, null: false, default: 0
      DateTime :created_at, null: false, default: Sequel::CURRENT_TIMESTAMP
      DateTime :updated_at, null: false, default: Sequel::CURRENT_TIMESTAMP

      unique [:sku, :location_code]
    end
  end
end
