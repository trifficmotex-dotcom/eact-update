-- eact_database.sql
-- Create EACT Database
CREATE DATABASE IF NOT EXISTS eact_logistics;
USE eact_logistics;

-- Contact Submissions Table
CREATE TABLE IF NOT EXISTS contact_submissions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    company_name VARCHAR(100),
    cargo_type VARCHAR(50) NOT NULL,
    preferred_route VARCHAR(100),
    message TEXT,
    submission_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('new', 'reviewed', 'contacted', 'quoted', 'closed') DEFAULT 'new',
    ip_address VARCHAR(45),
    user_agent TEXT,
    referral_source VARCHAR(50),
    follow_up_date DATE,
    notes TEXT
);

-- Cargo Types Table (for dropdown consistency)
CREATE TABLE IF NOT EXISTS cargo_types (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cargo_name VARCHAR(50) NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE
);

-- Routes Table (for dropdown consistency)
CREATE TABLE IF NOT EXISTS routes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    route_name VARCHAR(100) NOT NULL,
    origin VARCHAR(50),
    destination VARCHAR(50),
    estimated_time VARCHAR(50),
    is_active BOOLEAN DEFAULT TRUE
);

-- Insert Default Cargo Types
INSERT INTO cargo_types (cargo_name, description) VALUES
('General Goods', 'General consumer goods, electronics, clothing'),
('Perishable Goods', 'Food items, fresh produce, dairy products'),
('Hazardous Materials', 'Chemicals, fuels, hazardous substances'),
('Fragile Items', 'Glass, ceramics, electronics'),
('Machinery/Equipment', 'Industrial machinery, farming equipment'),
('Vehicles', 'Cars, trucks, motorcycles'),
('Construction Materials', 'Cement, steel, building materials'),
('Agricultural Products', 'Grains, seeds, fertilizers'),
('Medical Supplies', 'Pharmaceuticals, medical equipment'),
('Other', 'Other types of cargo');

-- Insert Default Routes
INSERT INTO routes (route_name, origin, destination, estimated_time) VALUES
('Kampala – Nairobi', 'Kampala', 'Nairobi', '1-2 days'),
('Kampala – Mombasa', 'Kampala', 'Mombasa', '2-3 days'),
('Kampala – Dar es Salaam', 'Kampala', 'Dar es Salaam', '3-4 days'),
('Kampala – Kigali', 'Kampala', 'Kigali', '1 day'),
('Kampala – Juba', 'Kampala', 'Juba', '1-2 days'),
('Kampala – Goma', 'Kampala', 'Goma', '1-2 days'),
('Nairobi – Kampala', 'Nairobi', 'Kampala', '1-2 days'),
('Mombasa – Kampala', 'Mombasa', 'Kampala', '2-3 days'),
('Dar es Salaam – Kampala', 'Dar es Salaam', 'Kampala', '3-4 days'),
('Other Route', 'Custom', 'Custom', 'Varies');

-- Newsletter Subscribers Table
CREATE TABLE IF NOT EXISTS newsletter_subscribers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(100) UNIQUE NOT NULL,
    full_name VARCHAR(100),
    company_name VARCHAR(100),
    subscribed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    subscription_source VARCHAR(50) DEFAULT 'website',
    confirmation_token VARCHAR(64),
    confirmed_at TIMESTAMP NULL
);

-- Quotes Table (for storing quote requests)
CREATE TABLE IF NOT EXISTS quotes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    submission_id INT,
    quote_amount DECIMAL(10, 2),
    currency VARCHAR(3) DEFAULT 'USD',
    quote_date DATE,
    valid_until DATE,
    status ENUM('draft', 'sent', 'accepted', 'rejected', 'expired') DEFAULT 'draft',
    notes TEXT,
    FOREIGN KEY (submission_id) REFERENCES contact_submissions(id) ON DELETE SET NULL
);

-- Create Indexes for Better Performance
CREATE INDEX idx_email ON contact_submissions(email);
CREATE INDEX idx_status ON contact_submissions(status);
CREATE INDEX idx_submission_date ON contact_submissions(submission_date);
CREATE INDEX idx_cargo_type ON contact_submissions(cargo_type);
CREATE INDEX idx_preferred_route ON contact_submissions(preferred_route);

-- Create Views for Easy Reporting
CREATE VIEW vw_submission_summary AS
SELECT 
    DATE(submission_date) as submission_day,
    COUNT(*) as total_submissions,
    COUNT(CASE WHEN status = 'new' THEN 1 END) as new_submissions,
    COUNT(CASE WHEN cargo_type = 'Perishable Goods' THEN 1 END) as perishable_goods,
    COUNT(CASE WHEN preferred_route LIKE 'Kampala%' THEN 1 END) as kampala_routes
FROM contact_submissions
GROUP BY DATE(submission_date);

CREATE VIEW vw_cargo_stats AS
SELECT 
    cargo_type,
    COUNT(*) as total_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM contact_submissions), 2) as percentage
FROM contact_submissions
GROUP BY cargo_type
ORDER BY total_count DESC;

-- Create Sample Data for Testing
INSERT INTO contact_submissions (full_name, email, phone_number, company_name, cargo_type, preferred_route, message) VALUES
('John Kamau', 'john.kamau@example.com', '+254712345678', 'Kamau Enterprises', 'General Goods', 'Kampala – Nairobi', 'Looking to transport electronics from Nairobi to Kampala'),
('Sarah Nalwoga', 'sarah.nalwoga@example.com', '+256712345678', 'Fresh Farms Uganda', 'Perishable Goods', 'Kampala – Kigali', 'Need refrigerated transport for fresh vegetables'),
('David Mwangi', 'david.mwangi@example.com', '+254723456789', 'Mwangi Construction', 'Construction Materials', 'Mombasa – Kampala', 'Request quote for cement transport from Mombasa'),
('Grace Akello', 'grace.akello@example.com', '+256734567890', 'Akello Pharmaceuticals', 'Medical Supplies', 'Kampala – Juba', 'Medical supplies delivery to South Sudan'),
('Michael Chen', 'michael.chen@example.com', '+255745678901', 'Tanzania Imports Ltd', 'Machinery/Equipment', 'Dar es Salaam – Kampala', 'Heavy machinery transport quote needed');
