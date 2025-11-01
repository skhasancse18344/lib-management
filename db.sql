-- ============================================================================
-- Lab Management System Database Schema
-- ============================================================================

-- Database তৈরি করা (যদি না থাকে)
CREATE DATABASE IF NOT EXISTS lab_management_system;
USE lab_management_system;

-- ============================================================================
-- 1. USERS TABLE (Login এর জন্য)
-- ============================================================================
DROP TABLE IF EXISTS users;
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('admin', 'technician', 'teacher') DEFAULT 'admin',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Default Admin User (Email: admin@lab.com, Password: admin123)
INSERT INTO users (email, password_hash, role) VALUES 
('admin@lab.com', '$2b$10$m/HccpBp0XRNkWHlCW880.wgVzdVFJrkHkjqxOa0qTyLfwstD0stS', 'admin');
-- Password hash হল: admin123 এর bcrypt hash

-- ============================================================================
-- 2. FLOORS TABLE (তলা/ফ্লোর)
-- ============================================================================
DROP TABLE IF EXISTS floors;
CREATE TABLE floors (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO floors (id, name, description) VALUES 
(1, 'Floor 1', 'Ground floor computer labs'),
(2, 'Floor 2', 'First floor advanced labs'),
(3, 'Floor 3', 'Second floor research labs'),
(4, 'Floor 4', 'Third floor project labs');

-- ============================================================================
-- 3. LABS TABLE (ল্যাবরেটরি)
-- ============================================================================
DROP TABLE IF EXISTS labs;
CREATE TABLE labs (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    floor_id INT NOT NULL,
    capacity INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (floor_id) REFERENCES floors(id) ON DELETE CASCADE
);

INSERT INTO labs (id, name, floor_id, capacity) VALUES 
-- Floor 1 Labs
(1, 'Lab 101', 1, 8),
(2, 'Lab 102', 1, 8),
(3, 'Lab 103', 1, 8),
(4, 'Lab 104', 1, 8),

-- Floor 2 Labs
(5, 'Lab 201', 2, 8),
(6, 'Lab 202', 2, 8),
(7, 'Lab 203', 2, 8),

-- Floor 3 Labs
(8, 'Lab 301', 3, 8),
(9, 'Lab 302', 3, 8),
(10, 'Lab 303', 3, 8),
(11, 'Lab 304', 3, 8),
(12, 'Lab 305', 3, 8),

-- Floor 4 Labs
(13, 'Lab 401', 4, 8),
(14, 'Lab 402', 4, 8);

-- ============================================================================
-- 4. PCS TABLE (কম্পিউটার)
-- ============================================================================
DROP TABLE IF EXISTS pcs;
CREATE TABLE pcs (
    id INT PRIMARY KEY AUTO_INCREMENT,
    pc_name VARCHAR(100) NOT NULL,
    lab_id INT NOT NULL,
    status ENUM('Active', 'Problem', 'Maintenance') DEFAULT 'Active',
    processor VARCHAR(255),
    memory VARCHAR(50),
    storage VARCHAR(50),
    os VARCHAR(100),
    last_maintenance DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (lab_id) REFERENCES labs(id) ON DELETE CASCADE
);

-- Floor 1, Lab 101 PCs (8 PCs)
INSERT INTO pcs (pc_name, lab_id, status, processor, memory, storage, os, last_maintenance) VALUES 
('PC-101-01', 1, 'Active', 'Intel Core i5-10400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-10-01'),
('PC-101-02', 1, 'Active', 'Intel Core i5-10400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-10-01'),
('PC-101-03', 1, 'Problem', 'Intel Core i5-10400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-09-15'),
('PC-101-04', 1, 'Active', 'Intel Core i5-10400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-10-01'),
('PC-101-05', 1, 'Active', 'Intel Core i5-10400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-10-01'),
('PC-101-06', 1, 'Active', 'Intel Core i5-10400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-10-01'),
('PC-101-07', 1, 'Active', 'Intel Core i5-10400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-10-01'),
('PC-101-08', 1, 'Active', 'Intel Core i5-10400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-10-01'),

-- Lab 102 PCs (8 PCs)
('PC-102-01', 2, 'Active', 'Intel Core i7-11700', '16GB', '1TB SSD', 'Windows 11 Pro', '2024-10-05'),
('PC-102-02', 2, 'Active', 'Intel Core i7-11700', '16GB', '1TB SSD', 'Windows 11 Pro', '2024-10-05'),
('PC-102-03', 2, 'Active', 'Intel Core i7-11700', '16GB', '1TB SSD', 'Windows 11 Pro', '2024-10-05'),
('PC-102-04', 2, 'Active', 'Intel Core i7-11700', '16GB', '1TB SSD', 'Windows 11 Pro', '2024-10-05'),
('PC-102-05', 2, 'Active', 'Intel Core i7-11700', '16GB', '1TB SSD', 'Windows 11 Pro', '2024-10-05'),
('PC-102-06', 2, 'Active', 'Intel Core i7-11700', '16GB', '1TB SSD', 'Windows 11 Pro', '2024-10-05'),
('PC-102-07', 2, 'Active', 'Intel Core i7-11700', '16GB', '1TB SSD', 'Windows 11 Pro', '2024-10-05'),
('PC-102-08', 2, 'Active', 'Intel Core i7-11700', '16GB', '1TB SSD', 'Windows 11 Pro', '2024-10-05'),

-- Lab 103 PCs (8 PCs)
('PC-103-01', 3, 'Problem', 'AMD Ryzen 5 5600X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-09-20'),
('PC-103-02', 3, 'Active', 'AMD Ryzen 5 5600X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-10'),
('PC-103-03', 3, 'Problem', 'AMD Ryzen 5 5600X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-09-20'),
('PC-103-04', 3, 'Active', 'AMD Ryzen 5 5600X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-10'),
('PC-103-05', 3, 'Active', 'AMD Ryzen 5 5600X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-10'),
('PC-103-06', 3, 'Active', 'AMD Ryzen 5 5600X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-10'),
('PC-103-07', 3, 'Active', 'AMD Ryzen 5 5600X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-10'),
('PC-103-08', 3, 'Active', 'AMD Ryzen 5 5600X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-10'),

-- Lab 104 PCs (8 PCs)
('PC-104-01', 4, 'Active', 'Intel Core i5-12400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-10-12'),
('PC-104-02', 4, 'Active', 'Intel Core i5-12400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-10-12'),
('PC-104-03', 4, 'Active', 'Intel Core i5-12400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-10-12'),
('PC-104-04', 4, 'Active', 'Intel Core i5-12400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-10-12'),
('PC-104-05', 4, 'Active', 'Intel Core i5-12400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-10-12'),
('PC-104-06', 4, 'Active', 'Intel Core i5-12400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-10-12'),
('PC-104-07', 4, 'Active', 'Intel Core i5-12400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-10-12'),
('PC-104-08', 4, 'Active', 'Intel Core i5-12400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-10-12'),

-- Floor 2 Labs (3 labs x 8 PCs = 24 PCs)
('PC-201-01', 5, 'Active', 'Intel Core i7-12700', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-10-08'),
('PC-201-02', 5, 'Active', 'Intel Core i7-12700', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-10-08'),
('PC-201-03', 5, 'Active', 'Intel Core i7-12700', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-10-08'),
('PC-201-04', 5, 'Active', 'Intel Core i7-12700', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-10-08'),
('PC-201-05', 5, 'Active', 'Intel Core i7-12700', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-10-08'),
('PC-201-06', 5, 'Active', 'Intel Core i7-12700', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-10-08'),
('PC-201-07', 5, 'Active', 'Intel Core i7-12700', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-10-08'),
('PC-201-08', 5, 'Problem', 'Intel Core i7-12700', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-09-28'),

('PC-202-01', 6, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-15'),
('PC-202-02', 6, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-15'),
('PC-202-03', 6, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-15'),
('PC-202-04', 6, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-15'),
('PC-202-05', 6, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-15'),
('PC-202-06', 6, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-15'),
('PC-202-07', 6, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-15'),
('PC-202-08', 6, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-15'),

('PC-203-01', 7, 'Active', 'Intel Core i5-11400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-10-03'),
('PC-203-02', 7, 'Active', 'Intel Core i5-11400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-10-03'),
('PC-203-03', 7, 'Active', 'Intel Core i5-11400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-10-03'),
('PC-203-04', 7, 'Active', 'Intel Core i5-11400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-10-03'),
('PC-203-05', 7, 'Active', 'Intel Core i5-11400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-10-03'),
('PC-203-06', 7, 'Active', 'Intel Core i5-11400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-10-03'),
('PC-203-07', 7, 'Active', 'Intel Core i5-11400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-10-03'),
('PC-203-08', 7, 'Active', 'Intel Core i5-11400', '8GB', '512GB SSD', 'Windows 10 Pro', '2024-10-03'),

-- Floor 3 Labs (5 labs x 8 PCs = 40 PCs)
('PC-301-01', 8, 'Active', 'Intel Core i9-12900K', '64GB', '2TB NVMe', 'Windows 11 Pro', '2024-10-18'),
('PC-301-02', 8, 'Active', 'Intel Core i9-12900K', '64GB', '2TB NVMe', 'Windows 11 Pro', '2024-10-18'),
('PC-301-03', 8, 'Problem', 'Intel Core i9-12900K', '64GB', '2TB NVMe', 'Windows 11 Pro', '2024-09-25'),
('PC-301-04', 8, 'Active', 'Intel Core i9-12900K', '64GB', '2TB NVMe', 'Windows 11 Pro', '2024-10-18'),
('PC-301-05', 8, 'Active', 'Intel Core i9-12900K', '64GB', '2TB NVMe', 'Windows 11 Pro', '2024-10-18'),
('PC-301-06', 8, 'Problem', 'Intel Core i9-12900K', '64GB', '2TB NVMe', 'Windows 11 Pro', '2024-09-25'),
('PC-301-07', 8, 'Active', 'Intel Core i9-12900K', '64GB', '2TB NVMe', 'Windows 11 Pro', '2024-10-18'),
('PC-301-08', 8, 'Active', 'Intel Core i9-12900K', '64GB', '2TB NVMe', 'Windows 11 Pro', '2024-10-18'),

('PC-302-01', 9, 'Active', 'AMD Ryzen 9 5950X', '32GB', '1TB SSD', 'Ubuntu 22.04', '2024-10-20'),
('PC-302-02', 9, 'Problem', 'AMD Ryzen 9 5950X', '32GB', '1TB SSD', 'Ubuntu 22.04', '2024-09-30'),
('PC-302-03', 9, 'Active', 'AMD Ryzen 9 5950X', '32GB', '1TB SSD', 'Ubuntu 22.04', '2024-10-20'),
('PC-302-04', 9, 'Active', 'AMD Ryzen 9 5950X', '32GB', '1TB SSD', 'Ubuntu 22.04', '2024-10-20'),
('PC-302-05', 9, 'Active', 'AMD Ryzen 9 5950X', '32GB', '1TB SSD', 'Ubuntu 22.04', '2024-10-20'),
('PC-302-06', 9, 'Active', 'AMD Ryzen 9 5950X', '32GB', '1TB SSD', 'Ubuntu 22.04', '2024-10-20'),
('PC-302-07', 9, 'Active', 'AMD Ryzen 9 5950X', '32GB', '1TB SSD', 'Ubuntu 22.04', '2024-10-20'),
('PC-302-08', 9, 'Active', 'AMD Ryzen 9 5950X', '32GB', '1TB SSD', 'Ubuntu 22.04', '2024-10-20'),

('PC-303-01', 10, 'Active', 'Intel Core i7-11700K', '16GB', '1TB SSD', 'Windows 10 Pro', '2024-10-07'),
('PC-303-02', 10, 'Active', 'Intel Core i7-11700K', '16GB', '1TB SSD', 'Windows 10 Pro', '2024-10-07'),
('PC-303-03', 10, 'Active', 'Intel Core i7-11700K', '16GB', '1TB SSD', 'Windows 10 Pro', '2024-10-07'),
('PC-303-04', 10, 'Active', 'Intel Core i7-11700K', '16GB', '1TB SSD', 'Windows 10 Pro', '2024-10-07'),
('PC-303-05', 10, 'Active', 'Intel Core i7-11700K', '16GB', '1TB SSD', 'Windows 10 Pro', '2024-10-07'),
('PC-303-06', 10, 'Active', 'Intel Core i7-11700K', '16GB', '1TB SSD', 'Windows 10 Pro', '2024-10-07'),
('PC-303-07', 10, 'Problem', 'Intel Core i7-11700K', '16GB', '1TB SSD', 'Windows 10 Pro', '2024-09-18'),
('PC-303-08', 10, 'Active', 'Intel Core i7-11700K', '16GB', '1TB SSD', 'Windows 10 Pro', '2024-10-07'),

('PC-304-01', 11, 'Active', 'AMD Ryzen 5 5600', '16GB', '512GB SSD', 'Ubuntu 20.04', '2024-10-11'),
('PC-304-02', 11, 'Active', 'AMD Ryzen 5 5600', '16GB', '512GB SSD', 'Ubuntu 20.04', '2024-10-11'),
('PC-304-03', 11, 'Active', 'AMD Ryzen 5 5600', '16GB', '512GB SSD', 'Ubuntu 20.04', '2024-10-11'),
('PC-304-04', 11, 'Active', 'AMD Ryzen 5 5600', '16GB', '512GB SSD', 'Ubuntu 20.04', '2024-10-11'),
('PC-304-05', 11, 'Active', 'AMD Ryzen 5 5600', '16GB', '512GB SSD', 'Ubuntu 20.04', '2024-10-11'),
('PC-304-06', 11, 'Problem', 'AMD Ryzen 5 5600', '16GB', '512GB SSD', 'Ubuntu 20.04', '2024-09-22'),
('PC-304-07', 11, 'Active', 'AMD Ryzen 5 5600', '16GB', '512GB SSD', 'Ubuntu 20.04', '2024-10-11'),
('PC-304-08', 11, 'Active', 'AMD Ryzen 5 5600', '16GB', '512GB SSD', 'Ubuntu 20.04', '2024-10-11'),

('PC-305-01', 12, 'Active', 'Intel Core i5-10400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-10-14'),
('PC-305-02', 12, 'Active', 'Intel Core i5-10400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-10-14'),
('PC-305-03', 12, 'Active', 'Intel Core i5-10400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-10-14'),
('PC-305-04', 12, 'Active', 'Intel Core i5-10400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-10-14'),
('PC-305-05', 12, 'Active', 'Intel Core i5-10400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-10-14'),
('PC-305-06', 12, 'Active', 'Intel Core i5-10400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-10-14'),
('PC-305-07', 12, 'Active', 'Intel Core i5-10400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-10-14'),
('PC-305-08', 12, 'Problem', 'Intel Core i5-10400', '8GB', '256GB SSD', 'Windows 10 Pro', '2024-09-19'),

-- Floor 4 Labs (2 labs x 8 PCs = 16 PCs)
('PC-401-01', 13, 'Active', 'Intel Core i7-12700K', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-10-22'),
('PC-401-02', 13, 'Active', 'Intel Core i7-12700K', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-10-22'),
('PC-401-03', 13, 'Active', 'Intel Core i7-12700K', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-10-22'),
('PC-401-04', 13, 'Active', 'Intel Core i7-12700K', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-10-22'),
('PC-401-05', 13, 'Active', 'Intel Core i7-12700K', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-10-22'),
('PC-401-06', 13, 'Active', 'Intel Core i7-12700K', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-10-22'),
('PC-401-07', 13, 'Active', 'Intel Core i7-12700K', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-10-22'),
('PC-401-08', 13, 'Active', 'Intel Core i7-12700K', '32GB', '1TB NVMe', 'Windows 11 Pro', '2024-10-22'),

('PC-402-01', 14, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-24'),
('PC-402-02', 14, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-24'),
('PC-402-03', 14, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-24'),
('PC-402-04', 14, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-24'),
('PC-402-05', 14, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-24'),
('PC-402-06', 14, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-24'),
('PC-402-07', 14, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-24'),
('PC-402-08', 14, 'Active', 'AMD Ryzen 7 5800X', '16GB', '512GB SSD', 'Ubuntu 22.04', '2024-10-24');

-- ============================================================================
-- 5. PROBLEMS TABLE (সমস্যা)
-- ============================================================================
DROP TABLE IF EXISTS problems;
CREATE TABLE problems (
    id INT PRIMARY KEY AUTO_INCREMENT,
    pc_id INT NOT NULL,
    description TEXT NOT NULL,
    severity ENUM('Low', 'Medium', 'High', 'Critical') DEFAULT 'Medium',
    status ENUM('Open', 'In Progress', 'Resolved') DEFAULT 'Open',
    reported_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    resolved_date TIMESTAMP NULL,
    FOREIGN KEY (pc_id) REFERENCES pcs(id) ON DELETE CASCADE
);

INSERT INTO problems (pc_id, description, severity, status, reported_date) VALUES 
(3, 'Monitor not displaying properly', 'High', 'Open', '2024-10-20 09:30:00'),
(19, 'Keyboard keys sticking', 'Low', 'Open', '2024-10-21 11:15:00'),
(27, 'Hard drive making noise', 'High', 'Open', '2024-10-19 14:20:00'),
(40, 'RAM not detected', 'Critical', 'Open', '2024-10-22 08:45:00'),
(67, 'System overheating', 'High', 'Open', '2024-10-21 16:30:00'),
(70, 'USB ports not working', 'Medium', 'Open', '2024-10-23 10:00:00'),
(86, 'Graphics card driver issues', 'Medium', 'Open', '2024-10-20 13:45:00'),
(94, 'Network adapter not connecting', 'Medium', 'Open', '2024-10-24 09:15:00'),
(104, 'BIOS settings reset randomly', 'High', 'Open', '2024-10-22 12:30:00');

-- ============================================================================
-- Summary Query (Check করার জন্য)
-- ============================================================================
SELECT 
    'Floors' AS entity, COUNT(*) AS count FROM floors
UNION ALL
SELECT 'Labs', COUNT(*) FROM labs
UNION ALL
SELECT 'PCs', COUNT(*) FROM pcs
UNION ALL
SELECT 'Problems (Open)', COUNT(*) FROM problems WHERE status = 'Open'
UNION ALL
SELECT 'Users', COUNT(*) FROM users;

-- ============================================================================
-- Database Setup Complete!
-- ============================================================================

