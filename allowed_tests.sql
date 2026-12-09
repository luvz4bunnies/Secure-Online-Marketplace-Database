--Test 1 Seller edits own listing:
SET ROLE marketplace_seller;

SELECT set_config(
    'app.current_user_id',
    '2',
    false
);

UPDATE listings
SET price = 39.99
WHERE listing_id = 1;

SELECT *
FROM listings
WHERE listing_id = 1;


--Test 2 Buyer places an order:
SET ROLE marketplace_buyer;

SELECT set_config(
    'app.current_user_id',
    '1',
    false
);

INSERT INTO orders (
    buyer_id,
    seller_id,
    total_amount
)
VALUES (
    1,
    2,
    19.99
);

--Test 3 Buyer views own order:
SET ROLE marketplace_buyer;

SELECT set_config(
    'app.current_user_id',
    '1',
    false
);

SELECT *
FROM public.orders;


--Test 4 Seller views required fulfillment information:
SET ROLE marketplace_seller;

SELECT set_config(
    'app.current_user_id',
    '2',
    false
);

SELECT *
FROM orders;

--Test 5 Message participant reads conversation:
SET ROLE marketplace_buyer;

SELECT set_config(
    'app.current_user_id',
    '1',
    false
);

SELECT *
FROM public.messages;

--Test 6 Auditor reads approved audit evidence:
SET ROLE marketplace_auditor;

SELECT *
FROM audit_events;