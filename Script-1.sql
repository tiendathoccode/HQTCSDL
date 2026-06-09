-- 1. Users
CREATE TABLE users (
    id INT IDENTITY(1,1) PRIMARY KEY,
    full_name NVARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    gender NVARCHAR(10),
    role VARCHAR(50) DEFAULT 'customer',
    status VARCHAR(50) DEFAULT 'active',
    created_at DATETIME2 DEFAULT GETDATE()
);

-- 2. Addresses
CREATE TABLE addresses (
    id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL,
    full_name NVARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    address_line NVARCHAR(MAX) NOT NULL,
    ward NVARCHAR(100),
    district NVARCHAR(100),
    province NVARCHAR(100),
    is_default BIT DEFAULT 0,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 3. Categories
CREATE TABLE categories (
    id INT IDENTITY(1,1) PRIMARY KEY,
    parent_id INT NULL,
    name NVARCHAR(255) NOT NULL,
    slug VARCHAR(255) UNIQUE NOT NULL,
    description NVARCHAR(MAX),
    image_url VARCHAR(255),
    FOREIGN KEY (parent_id) REFERENCES categories(id) -- SQL Server hạn chế nhiều cascade path, dùng No Action ở đây
);

-- 4. Products
CREATE TABLE products (
    id INT IDENTITY(1,1) PRIMARY KEY,
    category_id INT NULL,
    name NVARCHAR(255) NOT NULL,
    slug VARCHAR(255) UNIQUE NOT NULL,
    description NVARCHAR(MAX),
    brand NVARCHAR(100),
    base_price DECIMAL(10,2) NOT NULL,
    is_active BIT DEFAULT 1,
    created_at DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
);

-- 5. Product Variants
CREATE TABLE product_variants (
    id INT IDENTITY(1,1) PRIMARY KEY,
    product_id INT NOT NULL,
    size NVARCHAR(50),
    color NVARCHAR(50),
    price DECIMAL(10,2) NOT NULL,
    stock_qty INT NOT NULL DEFAULT 0,
    sku VARCHAR(100) UNIQUE NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- 6. Product Images
CREATE TABLE product_images (
    id INT IDENTITY(1,1) PRIMARY KEY,
    product_id INT NOT NULL,
    url VARCHAR(255) NOT NULL,
    is_primary BIT DEFAULT 0,
    sort_order INT DEFAULT 0,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- 7. Cart Items
CREATE TABLE cart_items (
    id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL,
    variant_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    updated_at DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (variant_id) REFERENCES product_variants(id) ON DELETE CASCADE
);

-- 8. Coupons
CREATE TABLE coupons (
    id INT IDENTITY(1,1) PRIMARY KEY,
    code VARCHAR(50) UNIQUE NOT NULL,
    discount_type VARCHAR(50) NOT NULL, 
    discount_value DECIMAL(10,2) NOT NULL,
    min_order_value DECIMAL(10,2) DEFAULT 0,
    usage_limit INT DEFAULT NULL,
    used_count INT DEFAULT 0,
    expires_at DATETIME2 NULL
);

-- 9. Orders
CREATE TABLE orders (
    id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL,
    address_id INT NOT NULL,
    coupon_id INT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    discount DECIMAL(10,2) DEFAULT 0,
    shipping_fee DECIMAL(10,2) DEFAULT 0,
    total DECIMAL(10,2) NOT NULL,
    status VARCHAR(50) DEFAULT 'pending',
    payment_status VARCHAR(50) DEFAULT 'unpaid',
    ordered_at DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (address_id) REFERENCES addresses(id),
    FOREIGN KEY (coupon_id) REFERENCES coupons(id) ON DELETE SET NULL
);

-- 10. Order Items
CREATE TABLE order_items (
    id INT IDENTITY(1,1) PRIMARY KEY,
    order_id INT NOT NULL,
    variant_id INT NULL,
    product_name NVARCHAR(255) NOT NULL,
    size NVARCHAR(50),
    color NVARCHAR(50),
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (variant_id) REFERENCES product_variants(id) ON DELETE SET NULL
);

-- 11. Payments
CREATE TABLE payments (
    id INT IDENTITY(1,1) PRIMARY KEY,
    order_id INT NOT NULL,
    method VARCHAR(50) NOT NULL,
    status VARCHAR(50) DEFAULT 'pending',
    transaction_id VARCHAR(255),
    amount DECIMAL(10,2) NOT NULL,
    paid_at DATETIME2 NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
);

-- 12. Reviews
CREATE TABLE reviews (
    id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    rating INT CHECK (rating >= 1 AND rating <= 5),
    comment NVARCHAR(MAX),
    created_at DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- ==========================================
-- DỮ LIỆU MẪU (SEED DATA)
-- Chú ý tiền tố N trước các chuỗi có tiếng Việt
-- ==========================================

INSERT INTO users (full_name, email, password_hash, phone, role) 
VALUES (N'Nguyễn Văn A', 'a@example.com', 'hashed_pw_123', '0901234567', 'customer');

INSERT INTO addresses (user_id, full_name, phone, address_line, ward, district, province, is_default)
VALUES (1, N'Nguyễn Văn A', '0901234567', N'123 Lê Lợi', N'Bến Nghé', N'Quận 1', N'Hồ Chí Minh', 1);

INSERT INTO categories (name, slug, description) 
VALUES (N'Áo Thun', 'ao-thun', N'Các loại áo thun nam nữ');

INSERT INTO products (category_id, name, slug, brand, base_price) 
VALUES (1, N'Áo Thun Basic', 'ao-thun-basic', N'LocalBrand', 150000.00);

INSERT INTO product_variants (product_id, size, color, price, stock_qty, sku) 
VALUES 
(1, N'M', N'Đen', 150000.00, 100, 'ATB-M-BLK'),
(1, N'L', N'Trắng', 150000.00, 50, 'ATB-L-WHT');

INSERT INTO coupons (code, discount_type, discount_value, min_order_value, usage_limit, expires_at)
VALUES ('WELCOME10', 'percent', 10.00, 100000.00, 1000, '2026-12-31 23:59:59');

INSERT INTO orders (user_id, address_id, coupon_id, subtotal, discount, shipping_fee, total, status, payment_status)
VALUES (1, 1, 1, 300000.00, 30000.00, 15000.00, 285000.00, 'processing', 'paid');

INSERT INTO order_items (order_id, variant_id, product_name, size, color, quantity, unit_price)
VALUES 
(1, 1, N'Áo Thun Basic', N'M', N'Đen', 2, 150000.00);

INSERT INTO payments (order_id, method, status, transaction_id, amount, paid_at)
VALUES (1, 'MOMO', 'completed', 'MOMO987654321', 285000.00, GETDATE());
