-- 1. Create database if it does not exist
SELECT 'CREATE DATABASE inventory_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'inventory_db')\gexec

\c inventory_db

-- 2. Create roles (idempotent)
DO $$
BEGIN
   IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'inv_admin') THEN
      CREATE ROLE inv_admin WITH LOGIN SUPERUSER CREATEDB CREATEROLE PASSWORD 'AdminPass123!';
   END IF;
   IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'inv_manager') THEN
      CREATE ROLE inv_manager WITH LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE PASSWORD 'ManagerPass123!';
   END IF;
   IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'inv_viewer') THEN
      CREATE ROLE inv_viewer WITH LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE PASSWORD 'ViewerPass123!';
   END IF;
END
$$;

-- 3. Create sample inventory tables
CREATE TABLE IF NOT EXISTS categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS products (
    product_id SERIAL PRIMARY KEY,
    sku VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL,
    category_id INT REFERENCES categories(category_id),
    quantity INT NOT NULL DEFAULT 0,
    unit_price NUMERIC(10, 2) NOT NULL
);

-- Seed sample inventory data
INSERT INTO categories (category_name)
VALUES ('Networking'), ('Storage'), ('Peripherals')
ON CONFLICT (category_name) DO NOTHING;

INSERT INTO products (sku, name, category_id, quantity, unit_price)
VALUES
    ('NET-101', 'Managed Gigabit Switch', 1, 15, 189.99),
    ('STR-202', '1TB NVMe Enterprise SSD', 2, 42, 119.50),
    ('PER-303', 'Mechanical Keyboard', 3, 30, 79.00)
ON CONFLICT (sku) DO NOTHING;

-- 4. Apply Role-Based Access Controls (RBAC)
REVOKE ALL ON DATABASE inventory_db FROM PUBLIC;
REVOKE ALL ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;

-- Admin: Full database ownership and schema privileges
GRANT ALL PRIVILEGES ON DATABASE inventory_db TO inv_admin;
GRANT ALL PRIVILEGES ON SCHEMA public TO inv_admin;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO inv_admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO inv_admin;

-- Manager: Read and write operational data, but cannot DROP tables or manage roles
GRANT CONNECT ON DATABASE inventory_db TO inv_manager;
GRANT USAGE ON SCHEMA public TO inv_manager;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO inv_manager;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO inv_manager;

-- Viewer: Strictly read-only access
GRANT CONNECT ON DATABASE inventory_db TO inv_viewer;
GRANT USAGE ON SCHEMA public TO inv_viewer;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO inv_viewer;
