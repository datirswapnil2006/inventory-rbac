# PostgreSQL Multi-Role Security Model (Inventory DB)

This project implements a role-based access control (RBAC) security model in PostgreSQL for a small inventory management database (`inventory_db`) and verifies permission boundaries across three distinct user tiers[cite: 5].

## Role Access Matrix

| Role | Privileges | Permitted Operations | Restricted Operations |
| :--- | :--- | :--- | :--- |
| `inv_admin` | `SUPERUSER`, `CREATEDB`, `CREATEROLE`, `ALL PRIVILEGES` | Full DDL/DML (`CREATE`, `DROP`, `ALTER`, `SELECT`, `INSERT`, `UPDATE`, `DELETE`) | None |
| `inv_manager` | `CONNECT`, `USAGE`, `SELECT`, `INSERT`, `UPDATE`, `DELETE` | Read and modify inventory records and sequences | Cannot `DROP`/`ALTER` tables, create databases, or manage roles |
| `inv_viewer` | `CONNECT`, `USAGE`, `SELECT` | Query `categories` and `products` tables | Cannot `INSERT`, `UPDATE`, `DELETE`, or modify schema objects |
