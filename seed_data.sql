
-- Secure Online Marketplace Database
-- Synthetic Seed Data


-- USERS

INSERT INTO users (
    username,
    email,
    password_hash,
    account_type
)
VALUES
(
    'buyer01',
    'buyer01@example.com',
    '$2b$12$buyerhash01',
    'buyer'
),
(
    'buyer02',
    'buyer02@example.com',
    '$2b$12$buyerhash02',
    'buyer'
),
(
    'seller01',
    'seller01@example.com',
    '$2b$12$sellerhash01',
    'seller'
),
(
    'seller02',
    'seller02@example.com',
    '$2b$12$sellerhash02',
    'seller'
),
(
    'support01',
    'support01@example.com',
    '$2b$12$supporthash01',
    'support'
),
(
    'admin01',
    'admin01@example.com',
    '$2b$12$adminhash01',
    'admin'
),
(
    'reviewer01',
    'reviewer01@example.com',
    '$2b$12$reviewerhash01',
    'admin'
);

-- PROFILES

INSERT INTO profiles (
    user_id,
    display_name,
    bio,
    location
)
VALUES
(1,'Buyer One','Marketplace buyer','Maryland'),
(2,'Buyer Two','Marketplace buyer','Virginia'),
(3,'Seller One','Electronics specialist','Maryland'),
(4,'Seller Two','Furniture specialist','Pennsylvania'),
(5,'Support Staff','Marketplace support','Ohio'),
(6,'Administrator','Marketplace administrator','Maryland'),
(7,'Approved Reviewer','Support case reviewer','Maryland');

-- CATEGORIES

INSERT INTO categories (
    category_name,
    description
)
VALUES
(
    'Electronics',
    'Consumer electronics'
),
(
    'Furniture',
    'Home and office furniture'
),
(
    'Books',
    'Books and educational content'
);

-- LISTINGS

INSERT INTO listings (
    seller_id,
    category_id,
    title,
    description,
    price,
    listing_status
)
VALUES
(
    3,
    1,
    'Gaming Laptop',
    'High performance gaming laptop',
    1200.00,
    'active'
),
(
    3,
    1,
    'Mechanical Keyboard',
    'RGB mechanical keyboard',
    85.00,
    'active'
),
(
    4,
    2,
    'Office Desk',
    'Large workstation desk',
    300.00,
    'active'
),
(
    4,
    2,
    'Office Chair',
    'Ergonomic office chair',
    150.00,
    'active'
);

-- ORDERS

INSERT INTO orders (
    buyer_id,
    order_status,
    total_amount
)
VALUES
(
    1,
    'completed',
    1200.00
),
(
    2,
    'paid',
    450.00
);

-- ORDER ITEMS

INSERT INTO order_items (
    order_id,
    listing_id,
    quantity,
    unit_price
)
VALUES
(
    1,
    1,
    1,
    1200.00
),
(
    2,
    3,
    1,
    300.00
),
(
    2,
    4,
    1,
    150.00
);

-- PAYMENT TOKENS

INSERT INTO payment_tokens (
    order_id,
    synthetic_reference,
    payment_status
)
VALUES
(
    1,
    'PAY-100001',
    'paid'
),
(
    2,
    'PAY-100002',
    'authorized'
);

-- MESSAGES

INSERT INTO messages (
    sender_id,
    recipient_id,
    message_text
)
VALUES
(
    1,
    3,
    'Is the laptop still available?'
),
(
    3,
    1,
    'Yes, it is still available.'
),
(
    2,
    4,
    'Can you provide dimensions for the desk?'
);

-- REVIEWS
-- Works with verify_completed_purchase trigger
-- Buyer 1 completed Order 1 containing Listing 1

INSERT INTO reviews (
    buyer_id,
    seller_id,
    listing_id,
    rating,
    review_text
)
VALUES
(
    1,
    3,
    1,
    5,
    'Excellent seller and fast shipping.'
);

-- SUPPORT CASES

INSERT INTO support_cases (
    reporting_user_id,
    assigned_staff_id,
    reviewer_id,
    case_description,
    case_status
)
VALUES
(
    1,
    5,
    7,
    'Buyer reported a delivery concern.',
    'investigating'
);

-- ACCOUNT ACTIONS

INSERT INTO account_actions (
    actor_id,
    action_type,
    action_description
)
VALUES
(
    6,
    'ROLE_CHANGE',
    'Administrator reviewed role assignments.'
);

-- AUDIT EVENTS

INSERT INTO audit_events (
    actor_id,
    event_type,
    event_description
)
VALUES
(
    1,
    'LOGIN_SUCCESS',
    'Buyer successfully authenticated.'
),
(
    NULL,
    'LOGIN_FAILURE',
    'Failed login attempt detected.'
),
(
    2,
    'ORDER_VIEW',
    'Buyer viewed order information.'
),
(
    4,
    'SUPPORT_CASE_ACCESS',
    'Support staff accessed assigned case.'
),
(
    7,
    'CASE_REVIEW',
    'Approved reviewer accessed support case.'
),
(
    6,
    'ROLE_CHANGE',
    'Administrator modified role assignments.'
),
(
    6,
    'POLICY_CHANGE',
    'Administrator reviewed row-level security policies.'
),
(
    NULL,
    'BACKUP_CREATED',
    'Database backup completed successfully.'
),
(
    NULL,
    'BACKUP_VERIFIED',
    'Backup verification completed successfully.'
),
(
    NULL,
    'BACKUP_RESTORED',
    'Database restored successfully.'
);