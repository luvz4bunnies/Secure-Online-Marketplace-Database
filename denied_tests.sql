--Test 7 Seller edits another seller listing:
SET ROLE marketplace_seller;

SELECT set_config(
    'app.current_user_id',
    '2',
    false
);

UPDATE listings
SET price = 2.99
WHERE listing_id = 4;


--Test 8 Buyer reads another buyer order:
SET ROLE marketplace_buyer;

SELECT set_config(
    'app.current_user_id',
    '1',
    false
);

SELECT *
FROM orders
WHERE buyer_id = 5;


--Test 9 Unauthorized user reads messages:
SET ROLE marketplace_buyer;

SELECT set_config(
    'app.current_user_id',
    '5',
    false
);

SELECT *
FROM messages
WHERE sender_id = 1;

--Test 10 Support staff accesses unrelated case:
SET ROLE marketplace_support;

SELECT *
FROM support_cases
WHERE assigned_staff_id <> 3;

--Test 11 Unapproved input changes SQL structure (SQL injection test):
SELECT *
FROM users
WHERE email = ''' OR 1=1 --';

--Test 12 Application role alters an RLS policy:
SET ROLE marketplace_app;

ALTER POLICY seller_update_own_listings
ON listings
USING (TRUE);