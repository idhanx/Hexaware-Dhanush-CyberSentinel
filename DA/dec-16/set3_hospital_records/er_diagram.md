# ER diagram - set 3

```mermaid
erDiagram
    DEPARTMENT ||--o{ DOCTOR : has
    DOCTOR ||--o{ VISIT : attends
    PATIENT ||--o{ VISIT : makes
    VISIT ||--o| BILLING : "billed in"
    DEPARTMENT {
        int dept_id PK
        varchar dept_name UK
    }
    DOCTOR {
        int doctor_id PK
        varchar doctor_name
        int dept_id FK
    }
    PATIENT {
        int patient_id PK
        varchar patient_name
        varchar address
        varchar phone
    }
    VISIT {
        int visit_id PK
        int patient_id FK
        int doctor_id FK
        date visit_date
        varchar diagnosis
        varchar prescription
    }
    BILLING {
        int bill_id PK
        int visit_id FK, UK
        decimal bill_amount
        varchar status
    }
```

```
DEPARTMENT 1---* DOCTOR 1---* VISIT *---1 PATIENT
                               |
                               1
                               |
                               0..1 BILLING
```

Clinical notes are in MongoDB (clinical_notes.patient_id and visit_id point to the sql ids).

## Three assumptions
1. A doctor belongs to exactly one department.
2. Each visit has one doctor and at most one bill (so visit_id is unique in billing).
3. A patient lives at one address (kept in patient table), and diagnosis and prescription are stored per visit because they change each time.
