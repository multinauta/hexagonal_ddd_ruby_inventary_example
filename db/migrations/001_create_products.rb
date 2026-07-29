Sequel.migration do
  change do
    create_table(:products) do
      primary_key :id
      String :sku, null: false, unique: true, index: true
      String :name, null: false
      String :description
      DateTime :created_at, null: false, default: Sequel::CURRENT_TIMESTAMP
      DateTime :updated_at, null: false, default: Sequel::CURRENT_TIMESTAMP
    end
  end
end
