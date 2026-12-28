
-- =====================================================
-- DeskMate Database Testing
-- =====================================================


-- 1. VERIFY ALL TABLES
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_type = 'BASE TABLE'
ORDER BY table_name;


-- 2. VERIFY SAMPLE DATA COUNTS
SELECT 'users' AS table_name, COUNT(*) AS total FROM users
UNION ALL
SELECT 'workspaces', COUNT(*) FROM workspaces
UNION ALL
SELECT 'rooms', COUNT(*) FROM rooms
UNION ALL
SELECT 'bookings', COUNT(*) FROM bookings
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews;


-- 3. TEST DUPLICATE EMAIL
-- Expected: UNIQUE constraint violation

INSERT INTO users (full_name, email, password_hash, role)
VALUES ('Test User', 'yohannes@example.com', 'test_hash', 'customer');


-- 4. TEST INVALID USER ROLE
-- Expected: CHECK constraint violation

INSERT INTO users (full_name, email, password_hash, role)
VALUES ('Test User', 'test@example.com', 'test_hash', 'manager');


-- 5. TEST INVALID FOREIGN KEY
-- Expected: FOREIGN KEY constraint violation

INSERT INTO workspaces
(owner_id, name, address, city, country)
VALUES
(999, 'Fake Workspace', 'Unknown Road', 'Addis Ababa', 'Ethiopia');


-- 6. TEST INVALID BOOKING TIME
-- Expected: CHECK constraint violation

INSERT INTO bookings
(customer_id, room_id, start_time, end_time, total_price)
VALUES
(1, 1, '2027-01-20 12:00:00', '2027-01-20 09:00:00', 150.00);


-- 7. TEST INVALID ROOM PRICE
-- Expected: CHECK constraint violation

INSERT INTO rooms
(workspace_id, name, room_type, capacity, price_per_hour)
VALUES
(1, 'Free Desk', 'desk', 1, 0);


-- =====================================================
-- END OF TEST QUERIES
-- =====================================================
