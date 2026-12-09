# ERD and state diagrams

```mermaid
erDiagram
  USERS ||--o| FARMER_PROFILES : has
  USERS ||--o| BUYER_PROFILES : has
  USERS ||--o{ ADDRESSES : owns
  USERS ||--o{ PRODUCTS : creates
  CATEGORIES ||--o{ PRODUCTS : groups
  UNITS ||--o{ PRODUCTS : measures
  PRODUCTS ||--o{ PRODUCT_IMAGES : has
  USERS ||--o{ ORDERS : buys
  USERS ||--o{ ORDERS : fulfills
  ORDERS ||--|{ ORDER_ITEMS : contains
  PRODUCTS ||--o{ ORDER_ITEMS : snapshots
  ORDERS ||--o{ ORDER_STATUS_HISTORY : records
  ORDERS ||--o| DELIVERIES : has
  ORDERS ||--o{ PAYMENTS : receives
  PAYMENTS ||--o{ PAYMENT_VERIFICATIONS : checks
  USERS ||--o{ REPORTS : files

  USERS { uuid id PK; string role; string status }
  FARMER_PROFILES { uuid user_id PK_FK; string farm_name; string location }
  BUYER_PROFILES { uuid user_id PK_FK; string buyer_name; string buyer_type }
  CATEGORIES { uuid id PK; string name_km; string name_en }
  UNITS { uuid id PK; string code; string name_km }
  PRODUCTS { uuid id PK; uuid farmer_id FK; decimal price; decimal available_qty; string status }
  PRODUCT_IMAGES { uuid id PK; uuid product_id FK; string object_key }
  ADDRESSES { uuid id PK; uuid user_id FK; string province; string district }
  ORDERS { uuid id PK; uuid buyer_id FK; uuid farmer_id FK; string status; decimal final_total }
  ORDER_ITEMS { uuid id PK; uuid order_id FK; decimal agreed_unit_price; decimal delivered_qty; string unit_snapshot }
  ORDER_STATUS_HISTORY { uuid id PK; uuid order_id FK; string status; uuid actor_id FK }
  PAYMENTS { uuid id PK; uuid order_id FK; string reference UK; decimal amount; string status }
  PAYMENT_VERIFICATIONS { uuid id PK; uuid payment_id FK; string trusted_reference; string outcome }
  DELIVERIES { uuid id PK; uuid order_id FK; datetime farmer_confirmed_at; datetime buyer_confirmed_at }
  REPORTS { uuid id PK; uuid reporter_id FK; uuid order_id FK; string reason; string status }
```

## Order state

```mermaid
stateDiagram-v2
  [*] --> REQUESTED
  REQUESTED --> ACCEPTED
  REQUESTED --> DECLINED
  REQUESTED --> CANCELLED
  ACCEPTED --> DELIVERY_CONFIRMED
  ACCEPTED --> CANCELLED
  DELIVERY_CONFIRMED --> AWAITING_PAYMENT
  AWAITING_PAYMENT --> COMPLETED: verified test payment
```

## Payment state

```mermaid
stateDiagram-v2
  [*] --> PENDING
  PENDING --> REPORTED: buyer submits reference
  REPORTED --> VERIFIED: trusted record matches
  REPORTED --> MISMATCHED: amount/currency/order/reference differs
  REPORTED --> DUPLICATE: reference already used
  MISMATCHED --> REPORTED: corrected report
```
