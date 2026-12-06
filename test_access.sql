\c inventory_db

-- Test 1: Viewer can SELECT
SET ROLE inv_viewer;
SELECT sku, name, quantity FROM products;

-- Test 2: Viewer cannot INSERT (expected: permission denied)
DO $$
BEGIN
   INSERT INTO products (sku, name, category_id, quantity, unit_price)
   VALUES ('ERR-001', 'Unauthorized Item', 1, 1, 10.00);
   RAISE EXCEPTION 'SECURITY FAILURE: inv_viewer was able to INSERT';
EXCEPTION WHEN insufficient_privilege THEN
   RAISE NOTICE 'PASS: inv_viewer INSERT blocked as expected';
END $$;

-- Test 3: Manager can INSERT and UPDATE
SET ROLE inv_manager;
INSERT INTO products (sku, name, category_id, quantity, unit_price)
VALUES ('NET-102', 'Cat6 Patch Panel', 1, 20, 45.00)
ON CONFLICT (sku) DO UPDATE SET quantity = 20;

-- Test 4: Manager cannot DROP table (expected: must be owner of table)
DO $$
BEGIN
   DROP TABLE products;
   RAISE EXCEPTION 'SECURITY FAILURE: inv_manager was able to DROP TABLE';
EXCEPTION WHEN insufficient_privilege THEN
   RAISE NOTICE 'PASS: inv_manager DROP TABLE blocked as expected';
END $$;

-- Test 5: Admin has full DDL and DML control
SET ROLE inv_admin;
DELETE FROM products WHERE sku = 'NET-102';
RESET ROLE;
