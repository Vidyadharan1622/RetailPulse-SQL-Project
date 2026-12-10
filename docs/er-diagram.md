# RetailPulse ER Diagram

~~~mermaid
erDiagram
 CUSTOMERS ||--o{ SALES_ORDERS : places
 SALES_ORDERS ||--|{ ORDER_ITEMS : contains
 PRODUCTS ||--o{ ORDER_ITEMS : appears_in
 CATEGORIES ||--o{ PRODUCTS : groups
 SUPPLIERS ||--o{ PRODUCTS : supplies
 PRODUCTS ||--|| INVENTORY : has
 SALES_ORDERS ||--o{ PAYMENTS : receives
 PRODUCTS ||--o{ INVENTORY_MOVEMENTS : records
 SALES_ORDERS o|--o{ INVENTORY_MOVEMENTS : causes
 SALES_ORDERS ||--o{ ORDER_STATUS_HISTORY : tracks
~~~

Order items retain the historical unit price at the time of purchase. Inventory movements store stock deltas, and order status history records changes.