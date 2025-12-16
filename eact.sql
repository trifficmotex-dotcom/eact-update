-- ============================================
-- EACT COMPANY DATABASE - COMPLETE SYSTEM
-- ============================================
-- Created for: Export/Import, Trading, E-commerce
-- ============================================

-- Create Database
CREATE DATABASE IF NOT EXISTS eact_company_db;
USE eact_company_db;

-- ============================================
-- 1. SYSTEM TABLES (Configuration & Users)
-- ============================================

-- Users/Roles Table
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    full_name VARCHAR(100) GENERATED ALWAYS AS (CONCAT(first_name, ' ', last_name)) STORED,
    role ENUM('admin', 'manager', 'sales', 'warehouse', 'accountant', 'viewer') DEFAULT 'sales',
    department VARCHAR(50),
    phone VARCHAR(20),
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    email_verified BOOLEAN DEFAULT FALSE,
    
    -- Preferences
    timezone VARCHAR(50) DEFAULT 'UTC',
    language VARCHAR(10) DEFAULT 'en',
    
    -- Security
    last_login DATETIME,
    failed_login_attempts INT DEFAULT 0,
    password_changed_at DATETIME,
    two_factor_enabled BOOLEAN DEFAULT FALSE,
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at DATETIME,
    
    INDEX idx_role (role),
    INDEX idx_department (department)
);

-- System Settings Table
CREATE TABLE system_settings (
    setting_id INT PRIMARY KEY AUTO_INCREMENT,
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value TEXT,
    setting_type ENUM('string', 'number', 'boolean', 'json', 'array') DEFAULT 'string',
    category VARCHAR(50),
    description TEXT,
    is_public BOOLEAN DEFAULT FALSE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================
-- 2. CORE BUSINESS TABLES
-- ============================================

-- Companies/Organizations
CREATE TABLE companies (
    company_id INT PRIMARY KEY AUTO_INCREMENT,
    company_code VARCHAR(20) UNIQUE NOT NULL,
    legal_name VARCHAR(200) NOT NULL,
    trading_name VARCHAR(200),
    company_type ENUM('customer', 'supplier', 'both', 'partner', 'logistics') DEFAULT 'customer',
    
    -- Registration Details
    registration_number VARCHAR(100),
    tax_id VARCHAR(100),
    vat_number VARCHAR(100),
    ein_number VARCHAR(100),
    
    -- Contact Information
    primary_email VARCHAR(100),
    primary_phone VARCHAR(20),
    fax_number VARCHAR(20),
    website VARCHAR(255),
    
    -- Address
    address_line1 VARCHAR(255),
    address_line2 VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100) DEFAULT 'United States',
    postal_code VARCHAR(20),
    
    -- Industry Classification
    industry VARCHAR(100),
    business_size ENUM('micro', 'small', 'medium', 'large', 'enterprise'),
    annual_revenue DECIMAL(20,2),
    employee_count INT,
    
    -- Financial Information
    credit_limit DECIMAL(15,2) DEFAULT 0.00,
    credit_terms INT DEFAULT 30, -- days
    currency_preference CHAR(3) DEFAULT 'USD',
    payment_method_preference VARCHAR(50),
    
    -- Status
    status ENUM('active', 'inactive', 'pending_approval', 'suspended', 'blacklisted') DEFAULT 'active',
    risk_level ENUM('low', 'medium', 'high') DEFAULT 'medium',
    
    -- Metadata
    assigned_to_user_id INT,
    source ENUM('referral', 'website', 'trade_show', 'cold_call', 'partner') DEFAULT 'website',
    
    -- Documents
    registration_document_path VARCHAR(500),
    tax_certificate_path VARCHAR(500),
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    onboarded_date DATE,
    
    FOREIGN KEY (assigned_to_user_id) REFERENCES users(user_id),
    
    INDEX idx_company_type (company_type),
    INDEX idx_status (status),
    INDEX idx_country (country)
);

-- Contacts (People within Companies)
CREATE TABLE contacts (
    contact_id INT PRIMARY KEY AUTO_INCREMENT,
    company_id INT NOT NULL,
    
    -- Personal Information
    salutation VARCHAR(10),
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    full_name VARCHAR(100) GENERATED ALWAYS AS (CONCAT(first_name, ' ', last_name)) STORED,
    job_title VARCHAR(100),
    department VARCHAR(50),
    
    -- Contact Information
    email VARCHAR(100) NOT NULL,
    work_phone VARCHAR(20),
    mobile_phone VARCHAR(20),
    personal_email VARCHAR(100),
    
    -- Communication Preferences
    preferred_contact_method ENUM('email', 'phone', 'whatsapp', 'sms', 'mail'),
    preferred_contact_time VARCHAR(50),
    language_preference VARCHAR(10) DEFAULT 'en',
    do_not_call BOOLEAN DEFAULT FALSE,
    do_not_email BOOLEAN DEFAULT FALSE,
    
    -- Role in Company
    contact_type ENUM('primary', 'billing', 'technical', 'decision_maker', 'influencer', 'user'),
    is_decision_maker BOOLEAN DEFAULT FALSE,
    purchase_authority ENUM('none', 'low', 'medium', 'high', 'full') DEFAULT 'medium',
    
    -- Personal Details
    birth_date DATE,
    anniversary_date DATE,
    linkedin_profile VARCHAR(255),
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    is_verified BOOLEAN DEFAULT FALSE,
    
    -- Metadata
    assigned_to_user_id INT,
    notes TEXT,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    last_contacted DATETIME,
    
    FOREIGN KEY (company_id) REFERENCES companies(company_id),
    FOREIGN KEY (assigned_to_user_id) REFERENCES users(user_id),
    
    UNIQUE KEY unique_email_company (email, company_id),
    INDEX idx_contact_type (contact_type),
    INDEX idx_is_active (is_active)
);

-- ============================================
-- 3. PRODUCTS & INVENTORY
-- ============================================

-- Product Categories
CREATE TABLE product_categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_code VARCHAR(20) UNIQUE NOT NULL,
    category_name VARCHAR(100) NOT NULL,
    parent_category_id INT,
    description TEXT,
    image_url VARCHAR(500),
    
    -- For international trade
    hs_chapter VARCHAR(10),
    hs_heading VARCHAR(10),
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (parent_category_id) REFERENCES product_categories(category_id)
);

-- Products Master Table
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_code VARCHAR(50) UNIQUE NOT NULL,
    sku VARCHAR(50) UNIQUE NOT NULL,
    product_name VARCHAR(200) NOT NULL,
    short_description VARCHAR(500),
    long_description TEXT,
    
    -- Categorization
    category_id INT,
    subcategory_id INT,
    
    -- Basic Information
    brand VARCHAR(100),
    manufacturer VARCHAR(100),
    manufacturer_code VARCHAR(50),
    origin_country CHAR(2),
    
    -- Measurements
    weight DECIMAL(10,3), -- in kg
    weight_unit ENUM('kg', 'g', 'lb', 'oz') DEFAULT 'kg',
    length DECIMAL(10,2),
    width DECIMAL(10,2),
    height DECIMAL(10,2),
    dimension_unit ENUM('cm', 'm', 'in', 'ft') DEFAULT 'cm',
    volume DECIMAL(10,3),
    volume_unit ENUM('l', 'ml', 'm3', 'ft3') DEFAULT 'l',
    
    -- For International Trade
    hs_code VARCHAR(12),
    export_code VARCHAR(50),
    import_code VARCHAR(50),
    customs_description TEXT,
    
    -- Hazard/Safety Information
    is_hazardous BOOLEAN DEFAULT FALSE,
    hazardous_class VARCHAR(50),
    un_number VARCHAR(20),
    
    -- Quality Information
    quality_standard VARCHAR(100),
    shelf_life_months INT,
    minimum_order_quantity INT DEFAULT 1,
    is_certified BOOLEAN DEFAULT FALSE,
    
    -- Pricing
    cost_price DECIMAL(12,2),
    base_price DECIMAL(12,2),
    retail_price DECIMAL(12,2),
    wholesale_price DECIMAL(12,2),
    currency CHAR(3) DEFAULT 'USD',
    
    -- Inventory
    reorder_point INT DEFAULT 10,
    reorder_quantity INT DEFAULT 50,
    max_stock_level INT,
    
    -- Status
    status ENUM('active', 'inactive', 'discontinued', 'pending') DEFAULT 'active',
    is_featured BOOLEAN DEFAULT FALSE,
    
    -- Digital Assets
    main_image_url VARCHAR(500),
    images JSON,
    documents JSON,
    specifications JSON,
    
    -- Manufacturing
    lead_time_days INT DEFAULT 7,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (category_id) REFERENCES product_categories(category_id),
    
    INDEX idx_category (category_id),
    INDEX idx_hs_code (hs_code),
    INDEX idx_status (status)
);

-- Inventory Locations/Warehouses
CREATE TABLE warehouses (
    warehouse_id INT PRIMARY KEY AUTO_INCREMENT,
    warehouse_code VARCHAR(20) UNIQUE NOT NULL,
    warehouse_name VARCHAR(100) NOT NULL,
    type ENUM('main', 'regional', 'transit', 'customer') DEFAULT 'main',
    
    -- Location Details
    address_line1 VARCHAR(255),
    address_line2 VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100),
    postal_code VARCHAR(20),
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    
    -- Contact
    manager_name VARCHAR(100),
    manager_phone VARCHAR(20),
    manager_email VARCHAR(100),
    
    -- Capacity
    total_area DECIMAL(10,2), -- in square meters
    used_area DECIMAL(10,2),
    capacity_units INT,
    
    -- Features
    is_temperature_controlled BOOLEAN DEFAULT FALSE,
    temperature_range VARCHAR(50),
    has_dangerous_goods_storage BOOLEAN DEFAULT FALSE,
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Stock Inventory
CREATE TABLE inventory (
    inventory_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT NOT NULL,
    warehouse_id INT NOT NULL,
    location_code VARCHAR(50),
    batch_number VARCHAR(100),
    
    -- Stock Information
    quantity_on_hand INT DEFAULT 0,
    quantity_allocated INT DEFAULT 0,
    quantity_available INT GENERATED ALWAYS AS (quantity_on_hand - quantity_allocated) STORED,
    minimum_stock_level INT DEFAULT 10,
    
    -- Batch Details
    manufacture_date DATE,
    expiry_date DATE,
    serial_numbers JSON,
    
    -- Cost Information
    unit_cost DECIMAL(12,2),
    average_cost DECIMAL(12,2),
    last_purchase_price DECIMAL(12,2),
    
    -- Status
    stock_status ENUM('in_stock', 'low_stock', 'out_of_stock', 'reserved', 'quarantined', 'expired') DEFAULT 'in_stock',
    
    -- Audit
    last_counted_date DATE,
    last_received_date DATE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id),
    
    UNIQUE KEY unique_product_warehouse_batch (product_id, warehouse_id, batch_number),
    INDEX idx_stock_status (stock_status),
    INDEX idx_expiry_date (expiry_date)
);

-- ============================================
-- 4. SALES & ORDERS MODULE
-- ============================================

-- Quotations/Proposals
CREATE TABLE quotations (
    quotation_id INT PRIMARY KEY AUTO_INCREMENT,
    quotation_number VARCHAR(50) UNIQUE NOT NULL,
    company_id INT NOT NULL,
    contact_id INT,
    
    -- Dates
    quotation_date DATE NOT NULL,
    valid_until DATE,
    
    -- Pricing
    subtotal DECIMAL(15,2),
    tax_amount DECIMAL(15,2),
    discount_amount DECIMAL(15,2),
    shipping_estimate DECIMAL(12,2),
    total_amount DECIMAL(15,2),
    currency CHAR(3) DEFAULT 'USD',
    
    -- Terms
    payment_terms VARCHAR(200),
    delivery_terms VARCHAR(200),
    incoterms VARCHAR(10),
    
    -- Status
    status ENUM('draft', 'sent', 'viewed', 'accepted', 'rejected', 'expired') DEFAULT 'draft',
    conversion_probability ENUM('low', 'medium', 'high') DEFAULT 'medium',
    
    -- Documents
    pdf_path VARCHAR(500),
    notes TEXT,
    
    created_by_user_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (company_id) REFERENCES companies(company_id),
    FOREIGN KEY (contact_id) REFERENCES contacts(contact_id),
    FOREIGN KEY (created_by_user_id) REFERENCES users(user_id),
    
    INDEX idx_quotation_date (quotation_date),
    INDEX idx_status (status)
);

-- Orders
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    order_number VARCHAR(50) UNIQUE NOT NULL,
    quotation_id INT,
    company_id INT NOT NULL,
    contact_id INT,
    
    -- Order Information
    order_date DATE NOT NULL,
    required_date DATE,
    promised_date DATE,
    
    -- Shipping Information
    shipping_address JSON,
    billing_address JSON,
    shipping_method VARCHAR(50),
    shipping_instructions TEXT,
    
    -- Financials
    subtotal DECIMAL(15,2),
    tax_amount DECIMAL(15,2),
    discount_amount DECIMAL(10,2),
    shipping_cost DECIMAL(10,2),
    handling_fee DECIMAL(10,2),
    insurance_cost DECIMAL(10,2),
    total_amount DECIMAL(15,2),
    currency CHAR(3) DEFAULT 'USD',
    exchange_rate DECIMAL(10,6) DEFAULT 1.000000,
    
    -- Payment
    payment_method VARCHAR(50),
    payment_status ENUM('pending', 'partial', 'paid', 'overdue', 'refunded', 'cancelled') DEFAULT 'pending',
    payment_terms VARCHAR(100),
    due_date DATE,
    
    -- Order Status
    order_status ENUM('draft', 'confirmed', 'processing', 'ready_to_ship', 'shipped', 'delivered', 'cancelled', 'returned', 'on_hold') DEFAULT 'draft',
    fulfillment_status ENUM('unfulfilled', 'partial', 'fulfilled') DEFAULT 'unfulfilled',
    
    -- International
    export_declaration_number VARCHAR(100),
    import_permit_number VARCHAR(100),
    
    -- Metadata
    sales_rep_user_id INT,
    customer_po_number VARCHAR(100),
    internal_notes TEXT,
    customer_notes TEXT,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    shipped_at DATETIME,
    delivered_at DATETIME,
    
    FOREIGN KEY (company_id) REFERENCES companies(company_id),
    FOREIGN KEY (contact_id) REFERENCES contacts(contact_id),
    FOREIGN KEY (quotation_id) REFERENCES quotations(quotation_id),
    FOREIGN KEY (sales_rep_user_id) REFERENCES users(user_id),
    
    INDEX idx_order_date (order_date),
    INDEX idx_order_status (order_status),
    INDEX idx_payment_status (payment_status)
);

-- Order Items
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    warehouse_id INT,
    
    -- Product Details at time of order
    product_code VARCHAR(50),
    product_name VARCHAR(200),
    product_description TEXT,
    
    -- Pricing
    unit_price DECIMAL(12,2),
    quantity INT NOT NULL,
    discount_percentage DECIMAL(5,2) DEFAULT 0.00,
    discount_amount DECIMAL(12,2) DEFAULT 0.00,
    tax_percentage DECIMAL(5,2),
    tax_amount DECIMAL(12,2),
    line_total DECIMAL(15,2),
    
    -- Inventory
    allocated_quantity INT DEFAULT 0,
    picked_quantity INT DEFAULT 0,
    shipped_quantity INT DEFAULT 0,
    
    -- Status
    item_status ENUM('pending', 'allocated', 'picked', 'packed', 'shipped', 'delivered', 'backordered', 'cancelled') DEFAULT 'pending',
    
    -- Batch Information
    batch_number VARCHAR(100),
    expiry_date DATE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id),
    
    INDEX idx_order_product (order_id, product_id)
);

-- ============================================
-- 5. SHIPPING & LOGISTICS
-- ============================================

-- Shipping Methods
CREATE TABLE shipping_methods (
    method_id INT PRIMARY KEY AUTO_INCREMENT,
    method_code VARCHAR(20) UNIQUE NOT NULL,
    method_name VARCHAR(100) NOT NULL,
    carrier_name VARCHAR(100),
    service_type VARCHAR(50),
    
    -- Coverage
    origin_countries JSON,
    destination_countries JSON,
    
    -- Pricing
    base_cost DECIMAL(10,2),
    cost_per_kg DECIMAL(10,2),
    min_charge DECIMAL(10,2),
    max_charge DECIMAL(10,2),
    
    -- Transit Times
    min_transit_days INT,
    max_transit_days INT,
    cutoff_time TIME,
    
    -- Restrictions
    max_weight DECIMAL(10,2),
    max_dimensions VARCHAR(100),
    hazardous_allowed BOOLEAN DEFAULT FALSE,
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Shipments
CREATE TABLE shipments (
    shipment_id INT PRIMARY KEY AUTO_INCREMENT,
    shipment_number VARCHAR(50) UNIQUE NOT NULL,
    order_id INT,
    
    -- Shipping Details
    shipping_method_id INT,
    carrier_tracking_number VARCHAR(100),
    carrier_name VARCHAR(100),
    
    -- Origin & Destination
    origin_warehouse_id INT,
    origin_address JSON,
    destination_address JSON,
    
    -- Package Details
    total_packages INT,
    total_weight DECIMAL(10,2),
    total_volume DECIMAL(10,2),
    dimension_weight DECIMAL(10,2),
    chargeable_weight DECIMAL(10,2),
    
    -- Costs
    shipping_cost DECIMAL(10,2),
    insurance_cost DECIMAL(10,2),
    fuel_surcharge DECIMAL(10,2),
    other_surcharges DECIMAL(10,2),
    total_cost DECIMAL(10,2),
    
    -- Dates
    pickup_date DATE,
    shipped_date DATE,
    estimated_delivery DATE,
    actual_delivery DATE,
    
    -- Status
    status ENUM('pending', 'picked_up', 'in_transit', 'out_for_delivery', 'delivered', 'exception', 'returned') DEFAULT 'pending',
    
    -- Documents
    awb_path VARCHAR(500),
    customs_doc_path VARCHAR(500),
    delivery_proof_path VARCHAR(500),
    
    notes TEXT,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (shipping_method_id) REFERENCES shipping_methods(method_id),
    FOREIGN KEY (origin_warehouse_id) REFERENCES warehouses(warehouse_id)
);

-- ============================================
-- 6. FINANCE & ACCOUNTING
-- ============================================

-- Invoices
CREATE TABLE invoices (
    invoice_id INT PRIMARY KEY AUTO_INCREMENT,
    invoice_number VARCHAR(50) UNIQUE NOT NULL,
    order_id INT,
    company_id INT NOT NULL,
    
    -- Dates
    invoice_date DATE NOT NULL,
    due_date DATE,
    
    -- Amounts
    subtotal DECIMAL(15,2),
    tax_amount DECIMAL(15,2),
    discount_amount DECIMAL(15,2),
    shipping_amount DECIMAL(12,2),
    total_amount DECIMAL(15,2),
    amount_paid DECIMAL(15,2) DEFAULT 0.00,
    balance_due DECIMAL(15,2) GENERATED ALWAYS AS (total_amount - amount_paid) STORED,
    currency CHAR(3) DEFAULT 'USD',
    
    -- Status
    status ENUM('draft', 'sent', 'viewed', 'partial', 'paid', 'overdue', 'cancelled', 'bad_debt') DEFAULT 'draft',
    
    -- Payment
    payment_method VARCHAR(50),
    payment_reference VARCHAR(100),
    
    -- Documents
    pdf_path VARCHAR(500),
    
    notes TEXT,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    paid_at DATETIME,
    
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (company_id) REFERENCES companies(company_id),
    
    INDEX idx_invoice_date (invoice_date),
    INDEX idx_status (status),
    INDEX idx_due_date (due_date)
);

-- Payments
CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    payment_number VARCHAR(50) UNIQUE NOT NULL,
    invoice_id INT,
    company_id INT NOT NULL,
    
    -- Payment Details
    payment_date DATE NOT NULL,
    payment_method ENUM('cash', 'check', 'bank_transfer', 'credit_card', 'paypal', 'western_union') NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    currency CHAR(3) DEFAULT 'USD',
    exchange_rate DECIMAL(10,6) DEFAULT 1.000000,
    
    -- References
    reference_number VARCHAR(100),
    bank_name VARCHAR(100),
    account_number VARCHAR(100),
    
    -- Check Specific
    check_number VARCHAR(50),
    check_date DATE,
    check_bank VARCHAR(100),
    
    -- Credit Card Specific
    card_last_four VARCHAR(4),
    card_type VARCHAR(20),
    transaction_id VARCHAR(100),
    
    -- Status
    status ENUM('pending', 'processing', 'completed', 'failed', 'refunded') DEFAULT 'pending',
    
    -- Metadata
    received_by_user_id INT,
    notes TEXT,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id),
    FOREIGN KEY (company_id) REFERENCES companies(company_id),
    FOREIGN KEY (received_by_user_id) REFERENCES users(user_id),
    
    INDEX idx_payment_date (payment_date),
    INDEX idx_status (status)
);

-- ============================================
-- 7. PROCUREMENT & SUPPLIER MANAGEMENT
-- ============================================

-- Purchase Orders
CREATE TABLE purchase_orders (
    po_id INT PRIMARY KEY AUTO_INCREMENT,
    po_number VARCHAR(50) UNIQUE NOT NULL,
    supplier_company_id INT NOT NULL,
    
    -- Dates
    po_date DATE NOT NULL,
    expected_delivery_date DATE,
    promised_delivery_date DATE,
    
    -- Financials
    subtotal DECIMAL(15,2),
    tax_amount DECIMAL(15,2),
    shipping_cost DECIMAL(12,2),
    total_amount DECIMAL(15,2),
    currency CHAR(3) DEFAULT 'USD',
    
    -- Status
    status ENUM('draft', 'sent', 'confirmed', 'partial_received', 'received', 'cancelled', 'closed') DEFAULT 'draft',
    
    -- Shipping
    shipping_method VARCHAR(100),
    shipping_terms VARCHAR(200),
    
    -- Metadata
    created_by_user_id INT,
    approved_by_user_id INT,
    notes TEXT,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (supplier_company_id) REFERENCES companies(company_id),
    FOREIGN KEY (created_by_user_id) REFERENCES users(user_id),
    FOREIGN KEY (approved_by_user_id) REFERENCES users(user_id)
);

-- ============================================
-- 8. CRM & ACTIVITY MANAGEMENT
-- ============================================

-- Communication Log
CREATE TABLE communication_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    company_id INT,
    contact_id INT,
    
    -- Communication Details
    communication_type ENUM('email', 'phone', 'meeting', 'chat', 'letter', 'social') NOT NULL,
    direction ENUM('incoming', 'outgoing') NOT NULL,
    
    -- Content
    subject VARCHAR(255),
    body TEXT,
    
    -- Participants
    from_email VARCHAR(100),
    to_email VARCHAR(100),
    from_phone VARCHAR(20),
    to_phone VARCHAR(20),
    
    -- Status
    status ENUM('sent', 'delivered', 'read', 'failed', 'pending') DEFAULT 'sent',
    
    -- Metadata
    duration_minutes INT,
    user_id INT,
    
    scheduled_at DATETIME,
    started_at DATETIME,
    ended_at DATETIME,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (company_id) REFERENCES companies(company_id),
    FOREIGN KEY (contact_id) REFERENCES contacts(contact_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    
    INDEX idx_communication_date (created_at),
    INDEX idx_type (communication_type)
);

-- Tasks/Activities
CREATE TABLE tasks (
    task_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    
    -- Assignment
    assigned_to_user_id INT,
    assigned_by_user_id INT,
    
    -- Related Entities
    related_to_type ENUM('company', 'contact', 'order', 'quotation', 'invoice') DEFAULT 'company',
    related_to_id INT,
    
    -- Dates
    due_date DATE,
    start_date DATE,
    completed_date DATE,
    
    -- Priority & Status
    priority ENUM('low', 'medium', 'high', 'urgent') DEFAULT 'medium',
    status ENUM('not_started', 'in_progress', 'completed', 'deferred', 'cancelled') DEFAULT 'not_started',
    
    -- Reminders
    reminder_sent BOOLEAN DEFAULT FALSE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (assigned_to_user_id) REFERENCES users(user_id),
    FOREIGN KEY (assigned_by_user_id) REFERENCES users(user_id)
);

-- ============================================
-- 9. REPORTS & ANALYTICS VIEWS
-- ============================================

-- Create useful views for reporting
CREATE VIEW vw_sales_summary AS
SELECT 
    DATE(o.order_date) as order_date,
    c.company_name,
    c.country,
    COUNT(o.order_id) as total_orders,
    SUM(o.total_amount) as total_sales,
    AVG(o.total_amount) as avg_order_value
FROM orders o
JOIN companies c ON o.company_id = c.company_id
WHERE o.order_status NOT IN ('cancelled', 'draft')
GROUP BY DATE(o.order_date), c.company_id;

CREATE VIEW vw_inventory_status AS
SELECT 
    p.product_code,
    p.product_name,
    w.warehouse_name,
    SUM(i.quantity_on_hand) as total_stock,
    SUM(i.quantity_allocated) as total_allocated,
    SUM(i.quantity_available) as total_available,
    p.reorder_point
FROM inventory i
JOIN products p ON i.product_id = p.product_id
JOIN warehouses w ON i.warehouse_id = w.warehouse_id
GROUP BY p.product_id, w.warehouse_id;

CREATE VIEW vw_accounts_receivable AS
SELECT 
    c.company_name,
    i.invoice_number,
    i.invoice_date,
    i.due_date,
    i.total_amount,
    i.amount_paid,
    i.balance_due,
    DATEDIFF(CURDATE(), i.due_date) as days_overdue
FROM invoices i
JOIN companies c ON i.company_id = c.company_id
WHERE i.status IN ('sent', 'partial')
AND i.balance_due > 0;

-- ============================================
-- 10. INITIAL DATA & DEFAULT SETTINGS
-- ============================================

-- Insert default admin user (password: Admin123!)
INSERT INTO users (username, email, password_hash, first_name, last_name, role, is_active)
VALUES ('admin', 'admin@eactcompany.com', '$2y$10$YourHashedPasswordHere', 'System', 'Administrator', 'admin', TRUE);

-- Insert default system settings
INSERT INTO system_settings (setting_key, setting_value, category, description) VALUES
('company_name', 'EACT Company Ltd', 'general', 'Company Legal Name'),
('company_email', 'info@eactcompany.com', 'general', 'Primary Company Email'),
('default_currency', 'USD', 'finance', 'Default Currency'),
('tax_rate', '0.10', 'finance', 'Default Tax Rate (10%)'),
('invoice_prefix', 'INV-', 'finance', 'Invoice Number Prefix'),
('order_prefix', 'ORD-', 'sales', 'Order Number Prefix'),
('quotation_valid_days', '30', 'sales', 'Quotation Validity in Days');

-- Insert sample shipping methods
INSERT INTO shipping_methods (method_code, method_name, carrier_name, base_cost, is_active) VALUES
('DHL_EXP', 'DHL Express', 'DHL', 45.00, TRUE),
('UPS_SAV', 'UPS Saver', 'UPS', 35.00, TRUE),
('FEDEX_ECO', 'FedEx Economy', 'FedEx', 25.00, TRUE),
('SEA_FRT', 'Sea Freight', 'Maersk', 1200.00, TRUE);

-- Insert main warehouse
INSERT INTO warehouses (warehouse_code, warehouse_name, type, city, country) VALUES
('WH-MAIN', 'Main Warehouse', 'main', 'New York', 'United States'),
('WH-EU', 'Europe Distribution', 'regional', 'Rotterdam', 'Netherlands'),
('WH-ASIA', 'Asia Hub', 'regional', 'Singapore', 'Singapore');

-- ============================================
-- STORED PROCEDURES FOR COMMON OPERATIONS
-- ============================================

-- Procedure to create new order
DELIMITER $$
CREATE PROCEDURE sp_create_order(
    IN p_company_id INT,
    IN p_contact_id INT,
    IN p_created_by INT
)
BEGIN
    DECLARE v_order_number VARCHAR(50);
    
    -- Generate order number
    SET v_order_number = CONCAT('ORD-', DATE_FORMAT(NOW(), '%Y%m%d-'), LPAD(FLOOR(RAND() * 10000), 4, '0'));
    
    -- Insert order
    INSERT INTO orders (order_number, company_id, contact_id, sales_rep_user_id, order_status)
    VALUES (v_order_number, p_company_id, p_contact_id, p_created_by, 'draft');
    
    SELECT LAST_INSERT_ID() as order_id, v_order_number as order_number;
END$$
DELIMITER ;

-- Procedure to update inventory
DELIMITER $$
CREATE PROCEDURE sp_update_inventory(
    IN p_product_id INT,
    IN p_warehouse_id INT,
    IN p_quantity_change INT,
    IN p_batch_number VARCHAR(100)
)
BEGIN
    DECLARE v_current_qty INT;
    
    -- Check if inventory record exists
    SELECT quantity_on_hand INTO v_current_qty
    FROM inventory 
    WHERE product_id = p_product_id 
    AND warehouse_id = p_warehouse_id
    AND (batch_number = p_batch_number OR (batch_number IS NULL AND p_batch_number IS NULL))
    LIMIT 1;
    
    IF v_current_qty IS NULL THEN
        -- Create new inventory record
        INSERT INTO inventory (product_id, warehouse_id, batch_number, quantity_on_hand)
        VALUES (p_product_id, p_warehouse_id, p_batch_number, GREATEST(p_quantity_change, 0));
    ELSE
        -- Update existing record
        UPDATE inventory 
        SET quantity_on_hand = GREATEST(v_current_qty + p_quantity_change, 0),
            updated_at = NOW()
        WHERE product_id = p_product_id 
        AND warehouse_id = p_warehouse_id
        AND (batch_number = p_batch_number OR (batch_number IS NULL AND p_batch_number IS NULL));
    END IF;
END$$
DELIMITER ;

-- ============================================
-- TRIGGERS FOR DATA INTEGRITY
-- ============================================

-- Trigger to update order total when items change
DELIMITER $$
CREATE TRIGGER trg_order_items_after_insert
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE orders 
    SET subtotal = (
        SELECT SUM(line_total) 
        FROM order_items 
        WHERE order_id = NEW.order_id
    ),
    updated_at = NOW()
    WHERE order_id = NEW.order_id;
END$$
DELIMITER ;

-- Trigger to update company status based on payment history
DELIMITER $$
CREATE TRIGGER trg_payments_after_insert
AFTER INSERT ON payments
FOR EACH ROW
BEGIN
    DECLARE v_overdue_count INT;
    
    -- Count overdue invoices for this company
    SELECT COUNT(*) INTO v_overdue_count
    FROM invoices 
    WHERE company_id = NEW.company_id 
    AND status = 'overdue'
    AND balance_due > 0;
    
    -- Update company risk level
    IF v_overdue_count > 2 THEN
        UPDATE companies 
        SET risk_level = 'high',
            updated_at = NOW()
        WHERE company_id = NEW.company_id;
    END IF;
END$$
DELIMITER ;

-- ============================================
-- FINAL SETUP: CREATE INDEXES FOR PERFORMANCE
-- ============================================

-- Additional performance indexes
CREATE INDEX idx_orders_company_date ON orders(company_id, order_date);
CREATE INDEX idx_invoices_company_status ON invoices(company_id, status, due_date);
CREATE INDEX idx_products_category_status ON products(category_id, status);
CREATE INDEX idx_inventory_product_status ON inventory(product_id, stock_status, expiry_date);
CREATE INDEX idx_contacts_company_active ON contacts(company_id, is_active, contact_type);
CREATE INDEX idx_communications_contact_date ON communication_logs(contact_id, created_at);

-- Create full-text search indexes for important search fields
ALTER TABLE products ADD FULLTEXT INDEX ft_product_search (product_name, product_code, description);
ALTER TABLE companies ADD FULLTEXT INDEX ft_company_search (legal_name, trading_name, primary_email);
ALTER TABLE contacts ADD FULLTEXT INDEX ft_contact_search (full_name, email, job_title);

-- ============================================
-- DATABASE USERS & PERMISSIONS (Optional)
-- ============================================

-- Example: Create database users with different permissions
-- CREATE USER 'eact_admin'@'localhost' IDENTIFIED BY 'StrongPassword123';
-- GRANT ALL PRIVILEGES ON eact_company_db.* TO 'eact_admin'@'localhost';

-- CREATE USER 'eact_sales'@'localhost' IDENTIFIED BY 'SalesPass123';
-- GRANT SELECT, INSERT, UPDATE ON eact_company_db.* TO 'eact_sales'@'localhost';
-- REVOKE DELETE ON eact_company_db.* FROM 'eact_sales'@'localhost';

-- CREATE USER 'eact_report'@'localhost' IDENTIFIED BY 'ReportPass123';
-- GRANT SELECT ON eact_company_db.* TO 'eact_report'@'localhost';

-- FLUSH PRIVILEGES;

-- ============================================
-- BACKUP PROCEDURE SCRIPT (Save as separate file)
-- ============================================
/*
#!/bin/bash
# backup_eact_db.sh
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/backups/eact_db"
mysqldump -u root -p eact_company_db > $BACKUP_DIR/eact_backup_$DATE.sql
find $BACKUP_DIR -name "*.sql" -mtime +30 -delete
*/

-- ============================================
-- DATABASE MAINTENANCE SCHEDULE (Add to crontab)
-- ============================================
/*
# Example crontab entries:
# 0 2 * * * /path/to/backup_eact_db.sh
# 0 3 * * 0 mysqlcheck -o eact_company_db
*/

-- ============================================
-- FINAL MESSAGE
-- ============================================
SELECT 'EACT Company Database created successfully!' as message;