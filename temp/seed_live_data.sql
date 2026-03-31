USE pharmacy_auth_db;

INSERT INTO users
    (id, address, created_at, email, is_active, mobile, name, password, role, updated_at)
VALUES
    (10, 'Head Office, Patna', NOW(), 'admin@pharmacy.com', b'1', '9000000000', 'Admin User', '$2a$10$k5zrwq7MHMc.k74mghCNpOhOzOb2MZLje8mVp4sxE7erREHPULEaC', 'ADMIN', NOW()),
    (11, 'Anand Nagar, Ara', NOW(), 'customer1@pharmacy.com', b'1', '8102418074', 'Customer One', '$2a$10$k5zrwq7MHMc.k74mghCNpOhOzOb2MZLje8mVp4sxE7erREHPULEaC', 'CUSTOMER', NOW()),
    (12, 'Boring Road, Patna', NOW(), 'customer2@pharmacy.com', b'1', '8102418075', 'Customer Two', '$2a$10$k5zrwq7MHMc.k74mghCNpOhOzOb2MZLje8mVp4sxE7erREHPULEaC', 'CUSTOMER', NOW())
ON DUPLICATE KEY UPDATE
    address = VALUES(address),
    is_active = VALUES(is_active),
    mobile = VALUES(mobile),
    name = VALUES(name),
    password = VALUES(password),
    role = VALUES(role),
    updated_at = NOW();

USE pharmacy_catalog_db;

INSERT INTO users
    (id, created_at, email, is_active, mobile, name, password, role, updated_at)
VALUES
    (10, NOW(), 'admin@pharmacy.com', b'1', '9000000000', 'Admin User', '$2a$10$k5zrwq7MHMc.k74mghCNpOhOzOb2MZLje8mVp4sxE7erREHPULEaC', 'ADMIN', NOW()),
    (11, NOW(), 'customer1@pharmacy.com', b'1', '8102418074', 'Customer One', '$2a$10$k5zrwq7MHMc.k74mghCNpOhOzOb2MZLje8mVp4sxE7erREHPULEaC', 'CUSTOMER', NOW()),
    (12, NOW(), 'customer2@pharmacy.com', b'1', '8102418075', 'Customer Two', '$2a$10$k5zrwq7MHMc.k74mghCNpOhOzOb2MZLje8mVp4sxE7erREHPULEaC', 'CUSTOMER', NOW()),
    (13, NOW(), 'vikash@gmail.com', b'1', '8102418074', 'vikash', '$2a$10$k5zrwq7MHMc.k74mghCNpOhOzOb2MZLje8mVp4sxE7erREHPULEaC', 'CUSTOMER', NOW())
ON DUPLICATE KEY UPDATE
    is_active = VALUES(is_active),
    mobile = VALUES(mobile),
    name = VALUES(name),
    password = VALUES(password),
    role = VALUES(role),
    updated_at = NOW();

INSERT INTO categories
    (id, created_at, description, image_url, is_active, name)
VALUES
    (1, NOW(), 'General medicines and daily pharmacy essentials', 'https://example.com/images/cat-medicines.jpg', b'1', 'Medicines'),
    (2, NOW(), 'Personal hygiene and self-care products', 'https://example.com/images/cat-personal-care.jpg', b'1', 'Personal Care'),
    (3, NOW(), 'Baby wellness and care products', 'https://example.com/images/cat-baby-care.jpg', b'1', 'Baby Care'),
    (4, NOW(), 'Health monitoring devices and accessories', 'https://example.com/images/cat-health-devices.jpg', b'1', 'Health Devices'),
    (5, NOW(), 'Ayurvedic wellness products', 'https://example.com/images/cat-ayurvedic.jpg', b'1', 'Ayurvedic'),
    (6, NOW(), 'Fitness and immunity support products', 'https://example.com/images/cat-fitness.jpg', b'1', 'Fitness')
ON DUPLICATE KEY UPDATE
    description = VALUES(description),
    image_url = VALUES(image_url),
    is_active = VALUES(is_active),
    name = VALUES(name);

INSERT INTO medicines
    (id, created_at, description, dosage_info, image_url, is_active, manufacturer, name, price, requires_prescription, side_effects, stock, updated_at, category_id)
VALUES
    (1, NOW(), 'Pain relief and fever reducer', '1 tablet after meals', 'https://example.com/images/paracetamol.jpg', b'1', 'Cipla', 'Paracetamol', 50.00, b'0', 'Rare nausea', 200, NOW(), 1),
    (2, NOW(), 'Antibiotic for bacterial infections', 'As prescribed by doctor', 'https://example.com/images/amoxicillin.jpg', b'1', 'Sun Pharma', 'Amoxicillin', 120.50, b'1', 'Mild stomach upset', 150, NOW(), 1),
    (3, NOW(), 'Vitamin supplement for immunity support', '1 tablet daily', 'https://example.com/images/vitamin-c.jpg', b'1', 'Himalaya', 'Vitamin C Tablets', 80.00, b'0', 'Rare acidity', 300, NOW(), 6),
    (4, NOW(), 'Cough relief syrup', '10 ml twice daily', 'https://example.com/images/cough-syrup.jpg', b'1', 'Dabur', 'Cough Syrup', 95.75, b'0', 'Drowsiness', 100, NOW(), 1),
    (5, NOW(), 'Blood sugar management medicine', 'As prescribed by doctor', 'https://example.com/images/metformin.jpg', b'1', 'Dr Reddy''s', 'Metformin', 130.00, b'1', 'Nausea', 120, NOW(), 1)
ON DUPLICATE KEY UPDATE
    description = VALUES(description),
    dosage_info = VALUES(dosage_info),
    image_url = VALUES(image_url),
    is_active = VALUES(is_active),
    manufacturer = VALUES(manufacturer),
    name = VALUES(name),
    price = VALUES(price),
    requires_prescription = VALUES(requires_prescription),
    side_effects = VALUES(side_effects),
    stock = VALUES(stock),
    updated_at = NOW(),
    category_id = VALUES(category_id);

INSERT INTO prescriptions
    (id, file_name, file_type, file_url, order_id, review_note, reviewed_at, status, uploaded_at, user_id)
VALUES
    (101, 'customer1-rx.pdf', 'application/pdf', 'https://example.com/prescriptions/customer1-rx.pdf', NULL, 'Initial approved sample', NOW(), 'APPROVED', NOW(), 548620077),
    (102, 'customer2-rx.pdf', 'application/pdf', 'https://example.com/prescriptions/customer2-rx.pdf', NULL, 'Pending pharmacist review', NULL, 'PENDING', NOW(), 1054178702),
    (103, 'vikash-rx.pdf', 'application/pdf', 'https://example.com/prescriptions/vikash-rx.pdf', NULL, 'Approved sample for gateway tests', NOW(), 'APPROVED', NOW(), 1182804943)
ON DUPLICATE KEY UPDATE
    file_name = VALUES(file_name),
    file_type = VALUES(file_type),
    file_url = VALUES(file_url),
    review_note = VALUES(review_note),
    reviewed_at = VALUES(reviewed_at),
    status = VALUES(status),
    uploaded_at = VALUES(uploaded_at),
    user_id = VALUES(user_id);

USE pharmacy_admin_db;

INSERT INTO categories
    (id, created_at, description, image_url, is_active, name)
VALUES
    (1, NOW(), 'General medicines and daily pharmacy essentials', 'https://example.com/images/cat-medicines.jpg', b'1', 'Medicines'),
    (2, NOW(), 'Personal hygiene and self-care products', 'https://example.com/images/cat-personal-care.jpg', b'1', 'Personal Care'),
    (3, NOW(), 'Baby wellness and care products', 'https://example.com/images/cat-baby-care.jpg', b'1', 'Baby Care'),
    (4, NOW(), 'Health monitoring devices and accessories', 'https://example.com/images/cat-health-devices.jpg', b'1', 'Health Devices'),
    (5, NOW(), 'Ayurvedic wellness products', 'https://example.com/images/cat-ayurvedic.jpg', b'1', 'Ayurvedic'),
    (6, NOW(), 'Fitness and immunity support products', 'https://example.com/images/cat-fitness.jpg', b'1', 'Fitness')
ON DUPLICATE KEY UPDATE
    description = VALUES(description),
    image_url = VALUES(image_url),
    is_active = VALUES(is_active),
    name = VALUES(name);

INSERT INTO medicines
    (id, created_at, description, dosage_info, image_url, is_active, manufacturer, name, price, requires_prescription, side_effects, stock, updated_at, category_id)
VALUES
    (1, NOW(), 'Pain relief and fever reducer', '1 tablet after meals', 'https://example.com/images/paracetamol.jpg', b'1', 'Cipla', 'Paracetamol', 50.00, b'0', 'Rare nausea', 200, NOW(), 1),
    (2, NOW(), 'Antibiotic for bacterial infections', 'As prescribed by doctor', 'https://example.com/images/amoxicillin.jpg', b'1', 'Sun Pharma', 'Amoxicillin', 120.50, b'1', 'Mild stomach upset', 150, NOW(), 1),
    (3, NOW(), 'Vitamin supplement for immunity support', '1 tablet daily', 'https://example.com/images/vitamin-c.jpg', b'1', 'Himalaya', 'Vitamin C Tablets', 80.00, b'0', 'Rare acidity', 300, NOW(), 6),
    (4, NOW(), 'Cough relief syrup', '10 ml twice daily', 'https://example.com/images/cough-syrup.jpg', b'1', 'Dabur', 'Cough Syrup', 95.75, b'0', 'Drowsiness', 100, NOW(), 1),
    (5, NOW(), 'Blood sugar management medicine', 'As prescribed by doctor', 'https://example.com/images/metformin.jpg', b'1', 'Dr Reddy''s', 'Metformin', 130.00, b'1', 'Nausea', 120, NOW(), 1)
ON DUPLICATE KEY UPDATE
    description = VALUES(description),
    dosage_info = VALUES(dosage_info),
    image_url = VALUES(image_url),
    is_active = VALUES(is_active),
    manufacturer = VALUES(manufacturer),
    name = VALUES(name),
    price = VALUES(price),
    requires_prescription = VALUES(requires_prescription),
    side_effects = VALUES(side_effects),
    stock = VALUES(stock),
    updated_at = NOW(),
    category_id = VALUES(category_id);

INSERT INTO prescriptions
    (id, file_name, file_type, file_url, order_id, review_note, reviewed_at, status, uploaded_at, user_id)
VALUES
    (101, 'customer1-rx.pdf', 'application/pdf', 'https://example.com/prescriptions/customer1-rx.pdf', NULL, 'Initial approved sample', NOW(), 'APPROVED', NOW(), 548620077),
    (102, 'customer2-rx.pdf', 'application/pdf', 'https://example.com/prescriptions/customer2-rx.pdf', NULL, 'Pending pharmacist review', NULL, 'PENDING', NOW(), 1054178702),
    (103, 'vikash-rx.pdf', 'application/pdf', 'https://example.com/prescriptions/vikash-rx.pdf', NULL, 'Approved sample for gateway tests', NOW(), 'APPROVED', NOW(), 1182804943)
ON DUPLICATE KEY UPDATE
    file_name = VALUES(file_name),
    file_type = VALUES(file_type),
    file_url = VALUES(file_url),
    review_note = VALUES(review_note),
    reviewed_at = VALUES(reviewed_at),
    status = VALUES(status),
    uploaded_at = VALUES(uploaded_at),
    user_id = VALUES(user_id);
