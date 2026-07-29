# Backend Control de Inventario de Bodega (Ruby Hexagonal + DDD + CQRS + Sequel + dry-container)

Prueba de concepto de un backend para control de inventario de bodega en Ruby puro (sin Rails), diseñado utilizando los principios de **Arquitectura Hexagonal (Ports & Adapters)**, **Domain-Driven Design (DDD)**, **CQRS** (Command Query Responsibility Segregation), Inyección de Dependencias con **`dry-container`** y **`dry-auto_inject`** (IoC container equivalente a InversifyJS), ORM liviano **Sequel** conectado a PostgreSQL y suite de pruebas de aceptación de endpoints con **RSpec** y **Rack::Test**.

---

## 🏛️ Arquitectura Hexagonal y Organización del Proyecto

```
lib/inventory/
├── domain/                    # CAPA DE DOMINIO (Reglas de negocio aisladas)
│   ├── value_objects/         # Value Objects (SKU, Quantity, LocationCode)
│   ├── entities/              # Entidades (Product, InventoryItem)
│   ├── services/              # Servicios de Dominio (InventoryDomainService)
│   └── ports/                 # Puertos (Interfaces abstractas de repositorios)
│       ├── product_repository_port.rb
│       └── inventory_repository_port.rb
├── application/               # CAPA DE APLICACIÓN (Casos de Uso - CQRS)
│   ├── commands/              # Comandos / Escritura (CreateProduct, AddStock, RemoveStock)
│   └── queries/               # Consultas / Lectura (GetProduct, GetStockLevel)
└── infrastructure/            # CAPA DE INFRAESTRUCTURA (Adaptadores)
    ├── repositories/          # Adaptadores de persistencia implementando Puertos
    │   ├── postgres_product_repository.rb
    │   └── postgres_inventory_repository.rb
    └── web/                   # Adaptador HTTP API (Sinatra / Rack)
        └── api.rb
```

---

## 🔑 Conceptos Aplicados

1. **Desacoplamiento e Inyección de Dependencias (IoC)**:
   - Configurado en `config/container.rb` mediante `dry-container` y `dry-auto_inject`.
   - Los casos de uso inyectan automáticamente sus dependencias de repositorio (`include Import['repositories.product_repository']`), permitiendo reemplazar la infraestructura o usar Mocks en tests sin alterar la capa de aplicación ni el dominio.

2. **Domain-Driven Design (DDD)**:
   - **Value Objects**: Objetos inmutables con validación estricta (`SKU`, `Quantity`, `LocationCode`).
   - **Entidades con Invariantes**: `InventoryItem` gestiona el estado de stock (`add_stock`, `remove_stock`) y previene estados inconsistentes (p. ej. remover más stock del disponible).
   - **Servicios de Dominio**: Lógica coordinada de negocio (`InventoryDomainService`).

3. **CQRS (Command Query Responsibility Segregation)**:
   - **Commands**: Alteran el estado del sistema (`CreateProductCommand`, `AddStockCommand`, `RemoveStockCommand`).
   - **Queries**: Lectura optimizada del modelo (`GetProductQuery`, `GetStockLevelQuery`).

4. **Patrón Repository (Puertos / Adaptadores)**:
   - Las interfaces están definidas en la capa de dominio (`ProductRepositoryPort`, `InventoryRepositoryPort`).
   - Las implementaciones concretas residen en la infraestructura (`PostgresProductRepository`, `PostgresInventoryRepository`) extendiendo Sequel para comunicarse con PostgreSQL.

---

## 🛠️ Requisitos e Instalación

### Requisitos Previos
- Ruby (>= 3.0.0)
- PostgreSQL corriendo en `localhost:5432` con usuario `postgres` y password `passw0rd`.

### Instalar Gemas
```bash
bundle install
```

### Migraciones de Base de Datos
Crear base de datos `inventory` (y `inventory_test` para pruebas) en PostgreSQL y ejecutar:
```bash
bundle exec rake db:migrate
```

---

## 🧪 Ejecución de Pruebas (RSpec + Endpoints Acceptance Tests)

Ejecutar la suite completa de pruebas unitarias y de aceptación:
```bash
bundle exec rspec
```

---

## 🚀 Iniciar el Servidor Web

Para iniciar la API REST en el puerto 9292:
```bash
bundle exec rackup config.ru -p 9292
```

---

## 📡 Endpoints de la API HTTP

| Método | Endpoint | Descripción | Body (JSON) |
|---|---|---|---|
| `POST` | `/api/v1/products` | Crear nuevo producto | `{"sku": "PROD-001", "name": "Taladro Industrial", "description": "1000W"}` |
| `GET` | `/api/v1/products/:sku` | Consultar producto por SKU | N/A |
| `POST` | `/api/v1/inventory/add` | Ingresar stock a una ubicación | `{"sku": "PROD-001", "location_code": "BOD-A1", "quantity": 25}` |
| `POST` | `/api/v1/inventory/remove` | Retirar stock de una ubicación | `{"sku": "PROD-001", "location_code": "BOD-A1", "quantity": 5}` |
| `GET` | `/api/v1/inventory/:sku` | Consultar niveles de stock por SKU | N/A |
