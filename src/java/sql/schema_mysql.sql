-- ============================================================
-- OCEAN VIEW RESORT RESERVATION SYSTEM
-- Complete Database with 40 Rooms
-- ============================================================

DROP DATABASE IF EXISTS ocean_view_resort;
CREATE DATABASE ocean_view_resort;
USE ocean_view_resort;

-- ============================================================
-- 1️⃣ USERS TABLE
-- ============================================================

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    contact_number VARCHAR(15) NOT NULL,
    address VARCHAR(255) NOT NULL,
    role ENUM('admin', 'customer') DEFAULT 'customer',
    failed_login_attempts INT DEFAULT 0,
    account_locked BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================================
-- 2️⃣ ROOM TYPE CONFIG TABLE
-- ============================================================

CREATE TABLE room_type_configs (
    type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) UNIQUE NOT NULL,
    rate_per_night DECIMAL(10,2) NOT NULL,
    max_occupancy INT NOT NULL,
    description VARCHAR(255)
);

-- ============================================================
-- 3️⃣ ROOMS TABLE (UPDATED STRUCTURE)
-- ============================================================

CREATE TABLE rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    room_number VARCHAR(10) UNIQUE NOT NULL,
    type_id INT NOT NULL,
    is_available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (type_id) REFERENCES room_type_configs(type_id)
        ON DELETE CASCADE
);

-- ============================================================
-- 4️⃣ RESERVATIONS TABLE
-- ============================================================

CREATE TABLE reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    room_id INT,
    guest_name VARCHAR(100) NOT NULL,
    contact_number VARCHAR(15) NOT NULL,
    address VARCHAR(255) NOT NULL,
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    total_cost DECIMAL(10,2) DEFAULT 0.00,
    status ENUM('pending', 'confirmed', 'cancelled') DEFAULT 'confirmed',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE CASCADE
);

CREATE INDEX idx_dates ON reservations(check_in, check_out);

-- ============================================================
-- 5️⃣ INSERT ROOM TYPES
-- ============================================================

INSERT INTO room_type_configs (type_name, rate_per_night, max_occupancy, description) VALUES
('Single', 1000.00, 1, 'Cozy single room with ocean view'),
('Double', 5000.00, 2, 'Spacious double room with balcony'),
('Suite', 10000.00, 4, 'Luxury suite with living area'),
('Family', 8000.00, 6, 'Large family room with kids corner'),
('Deluxe', 15000.00, 2, 'Premium deluxe room with jacuzzi');

-- ============================================================
-- 6️⃣ INSERT ADMIN USER
-- ============================================================

INSERT INTO users (name, email, password, contact_number, address, role)
VALUES ('Admin User', 'admin@oceanview.com', 'admin123', '1234567890', 'Admin Address', 'admin');

-- ============================================================
-- 7️⃣ INSERT 40 ROOMS (8 PER TYPE)
-- ============================================================

-- Single Rooms
INSERT INTO rooms (room_number, type_id)
SELECT '101', type_id FROM room_type_configs WHERE type_name='Single';
INSERT INTO rooms (room_number, type_id)
SELECT '102', type_id FROM room_type_configs WHERE type_name='Single';
INSERT INTO rooms (room_number, type_id)
SELECT '103', type_id FROM room_type_configs WHERE type_name='Single';
INSERT INTO rooms (room_number, type_id)
SELECT '104', type_id FROM room_type_configs WHERE type_name='Single';
INSERT INTO rooms (room_number, type_id)
SELECT '105', type_id FROM room_type_configs WHERE type_name='Single';
INSERT INTO rooms (room_number, type_id)
SELECT '106', type_id FROM room_type_configs WHERE type_name='Single';
INSERT INTO rooms (room_number, type_id)
SELECT '107', type_id FROM room_type_configs WHERE type_name='Single';
INSERT INTO rooms (room_number, type_id)
SELECT '108', type_id FROM room_type_configs WHERE type_name='Single';

-- Double Rooms
INSERT INTO rooms (room_number, type_id)
SELECT '201', type_id FROM room_type_configs WHERE type_name='Double';
INSERT INTO rooms (room_number, type_id)
SELECT '202', type_id FROM room_type_configs WHERE type_name='Double';
INSERT INTO rooms (room_number, type_id)
SELECT '203', type_id FROM room_type_configs WHERE type_name='Double';
INSERT INTO rooms (room_number, type_id)
SELECT '204', type_id FROM room_type_configs WHERE type_name='Double';
INSERT INTO rooms (room_number, type_id)
SELECT '205', type_id FROM room_type_configs WHERE type_name='Double';
INSERT INTO rooms (room_number, type_id)
SELECT '206', type_id FROM room_type_configs WHERE type_name='Double';
INSERT INTO rooms (room_number, type_id)
SELECT '207', type_id FROM room_type_configs WHERE type_name='Double';
INSERT INTO rooms (room_number, type_id)
SELECT '208', type_id FROM room_type_configs WHERE type_name='Double';

-- Suite Rooms
INSERT INTO rooms (room_number, type_id)
SELECT '301', type_id FROM room_type_configs WHERE type_name='Suite';
INSERT INTO rooms (room_number, type_id)
SELECT '302', type_id FROM room_type_configs WHERE type_name='Suite';
INSERT INTO rooms (room_number, type_id)
SELECT '303', type_id FROM room_type_configs WHERE type_name='Suite';
INSERT INTO rooms (room_number, type_id)
SELECT '304', type_id FROM room_type_configs WHERE type_name='Suite';
INSERT INTO rooms (room_number, type_id)
SELECT '305', type_id FROM room_type_configs WHERE type_name='Suite';
INSERT INTO rooms (room_number, type_id)
SELECT '306', type_id FROM room_type_configs WHERE type_name='Suite';
INSERT INTO rooms (room_number, type_id)
SELECT '307', type_id FROM room_type_configs WHERE type_name='Suite';
INSERT INTO rooms (room_number, type_id)
SELECT '308', type_id FROM room_type_configs WHERE type_name='Suite';

-- Family Rooms
INSERT INTO rooms (room_number, type_id)
SELECT '401', type_id FROM room_type_configs WHERE type_name='Family';
INSERT INTO rooms (room_number, type_id)
SELECT '402', type_id FROM room_type_configs WHERE type_name='Family';
INSERT INTO rooms (room_number, type_id)
SELECT '403', type_id FROM room_type_configs WHERE type_name='Family';
INSERT INTO rooms (room_number, type_id)
SELECT '404', type_id FROM room_type_configs WHERE type_name='Family';
INSERT INTO rooms (room_number, type_id)
SELECT '405', type_id FROM room_type_configs WHERE type_name='Family';
INSERT INTO rooms (room_number, type_id)
SELECT '406', type_id FROM room_type_configs WHERE type_name='Family';
INSERT INTO rooms (room_number, type_id)
SELECT '407', type_id FROM room_type_configs WHERE type_name='Family';
INSERT INTO rooms (room_number, type_id)
SELECT '408', type_id FROM room_type_configs WHERE type_name='Family';

-- Deluxe Rooms
INSERT INTO rooms (room_number, type_id)
SELECT '501', type_id FROM room_type_configs WHERE type_name='Deluxe';
INSERT INTO rooms (room_number, type_id)
SELECT '502', type_id FROM room_type_configs WHERE type_name='Deluxe';
INSERT INTO rooms (room_number, type_id)
SELECT '503', type_id FROM room_type_configs WHERE type_name='Deluxe';
INSERT INTO rooms (room_number, type_id)
SELECT '504', type_id FROM room_type_configs WHERE type_name='Deluxe';
INSERT INTO rooms (room_number, type_id)
SELECT '505', type_id FROM room_type_configs WHERE type_name='Deluxe';
INSERT INTO rooms (room_number, type_id)
SELECT '506', type_id FROM room_type_configs WHERE type_name='Deluxe';
INSERT INTO rooms (room_number, type_id)
SELECT '507', type_id FROM room_type_configs WHERE type_name='Deluxe';
INSERT INTO rooms (room_number, type_id)
SELECT '508', type_id FROM room_type_configs WHERE type_name='Deluxe';

-- ============================================================
-- DATABASE READY ✅
-- ============================================================