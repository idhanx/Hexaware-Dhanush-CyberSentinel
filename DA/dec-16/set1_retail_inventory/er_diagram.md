# ER diagram - set 1

```mermaid
erDiagram
    CATEGORY ||--o{ PRODUCT : has
    SUPPLIER ||--o{ PRODUCT : supplies
    PRODUCT ||--o{ STOCK : "kept as"
    WAREHOUSE ||--o{ STOCK : holds
    CATEGORY {
        int category_id PK
        varchar category_name UK
    }
    SUPPLIER {
        int supplier_id PK
        varchar supplier_name UK
        varchar supplier_phone
    }
    WAREHOUSE {
        int warehouse_id PK
        varchar warehouse_name UK
        varchar city
    }
    PRODUCT {
        varchar sku PK
        varchar product_name
        int category_id FK
        int supplier_id FK
        varchar status
    }
    STOCK {
        varchar sku PK, FK
        int warehouse_id PK, FK
        int quantity
        int reorder_level
    }
```

Plain text version:

```
CATEGORY (1) ----< PRODUCT >---- (1) SUPPLIER
                      |
                      | 1
                      |
                      * 
WAREHOUSE (1) ----< STOCK   (pk = sku + warehouse_id)
```

Reviews are not in the ER because they live in MongoDB (reviews.sku points to product.sku).
