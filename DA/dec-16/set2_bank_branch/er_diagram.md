# ER diagram - set 2

```mermaid
erDiagram
    BRANCH ||--o{ MANAGER : employs
    MANAGER ||--o{ ACCOUNT : manages
    CUSTOMER ||--o{ ACCOUNT : owns
    ACCOUNT ||--o{ BANK_TXN : has
    BRANCH {
        int branch_id PK
        varchar branch_name UK
        varchar city
    }
    MANAGER {
        int manager_id PK
        varchar manager_name
        int branch_id FK
    }
    CUSTOMER {
        int customer_id PK
        varchar customer_name
        varchar address
        varchar phone UK
    }
    ACCOUNT {
        int account_id PK
        varchar account_number UK
        int customer_id FK
        int manager_id FK
        varchar account_type
        decimal balance
        date opened_on
    }
    BANK_TXN {
        int txn_id PK
        int account_id FK
        varchar txn_type
        decimal amount
        datetime txn_date
    }
```

```
BRANCH 1---* MANAGER 1---* ACCOUNT *---1 CUSTOMER
                              |
                              1
                              |
                              * BANK_TXN
```
