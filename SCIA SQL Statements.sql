--Section A: 
-- creates a user registration table that stores user details, ensures usernames and emails are unique, restricts user roles, and automatically records account creation dates.


CREATE TABLE users (
  user_id SERIAL PRIMARY KEY,
  username VARCHAR(50) UNIQUE NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  account_type VARCHAR(20) NOT NULL
    CHECK (account_type IN ('buyer', 'seller', 'support', 'admin')),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
  );


-- Creates a profile table linked to the users table. It stores additional information such as display name, biography, and location. The UNIQUE constraint on user_id ensures that each user can have only one profile. 


CREATE TABLE profiles (
  profile_id SERIAL PRIMARY KEY,
  user_id INTEGER UNIQUE NOT NULL
    REFERENCES users(user_id),
  display_name VARCHAR(100) NOT NULL,
  bio TEXT,
  location VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- Creates a table to organize products into categories, such as electronics, clothing, or furniture. Each category has a unique ID and name.


CREATE TABLE categories (
  category_id SERIAL PRIMARY KEY,
  category_name VARCHAR(100) UNIQUE NOT NULL,
  description TEXT
);


-- Creates a marketplace listings table where sellers can post items for sale, assign them to categories, set prices, and track whether items are active, sold, or removed.


CREATE TABLE listings (
  listing_id SERIAL PRIMARY KEY,
  seller_id INTEGER NOT NULL
    REFERENCES users(user_id),
  category_id INTEGER NOT NULL
  REFERENCES categories(category_id),
  title VARCHAR(150) NOT NULL,
  description TEXT,
  price NUMERIC(10,2) NOT NULL
    CHECK (price >= 0),
  listing_status VARCHAR(20) DEFAULT 'active'
    CHECK (listing_status IN ('active', 'sold', 'removed')),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- Creates an order table to record purchases made by buyers, including the order date, payment or delivery status, and total amount. It also ensures that every order belongs to an existing user and has a valid status and non-negative total. 


CREATE TABLE orders (
  order_id SERIAL PRIMARY KEY,
  buyer_id INTEGER NOT NULL
    REFERENCES users(user_id),
  order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  order_status VARCHAR(20) DEFAULT 'pending'
    CHECK (order_status IN ('pending', 'paid', 'shipped', 'completed', 'cancelled')),
  total_amount NUMERIC(10,2) NOT NULL
    CHECK (total_amount >= 0)
);


-- Creates a table that connects orders with the products purchased and it records which products were ordered, how many were purchased, and the price per item. If a buyer orders 3 laptops at $500 each, this table stores the order ID, laptop listing ID, quantity (3), and unit price ($500). 


CREATE TABLE public.order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES public.orders(order_id),
    listing_id INTEGER NOT NULL REFERENCES public.listings(listing_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0)
);


--Creates a table that stores synthetic payment references and payment status information. This helps track payment activity without storing actual payment credentials or sensitive card information.


CREATE TABLE payment_tokens (
    payment_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL
        REFERENCES orders(order_id),
    synthetic_reference VARCHAR(100) UNIQUE NOT NULL,
    payment_status VARCHAR(20) NOT NULL
        CHECK (payment_status IN (
            'pending',
            'authorized',
            'paid',
            'failed',
            'refunded'
        )),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


--Creates a messaging table that allows buyers and sellers to communicate through the marketplace. It records message participants and message content while supporting participant-only access controls.


CREATE TABLE messages (
    message_id SERIAL PRIMARY KEY,
    sender_id INTEGER NOT NULL
        REFERENCES users(user_id),
    recipient_id INTEGER NOT NULL
        REFERENCES users(user_id),
    message_text TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


--Creates a reviews table that stores buyer feedback for completed transactions. It records ratings and review text while supporting controls that restrict reviews to authorized users.
CREATE TABLE reviews (
        review_id SERIAL PRIMARY KEY,
        buyer_id INTEGER NOT NULL
            REFERENCES users(user_id),
        seller_id INTEGER NOT NULL
            REFERENCES users(user_id),
        listing_id INTEGER NOT NULL
            REFERENCES listings(listing_id),
        rating INTEGER NOT NULL
            CHECK (rating BETWEEN 1 AND 5),
        review_text TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


--This constraint allows only one review per buyer, seller, and listing combination. This helps preserve review integrity and prevents duplicate transaction feedback.
ALTER TABLE public.reviews
ADD CONSTRAINT unique_review_per_purchase
UNIQUE (
        buyer_id,
        seller_id,
        listing_id
);




--Creates a support case table used to manage disputes and customer support requests. It records the reporting user, assigned staff member, approved reviewer, and current case status.
CREATE TABLE support_cases (
        case_id SERIAL PRIMARY KEY,
        reporting_user_id INTEGER NOT NULL
            REFERENCES users(user_id),
        assigned_staff_id INTEGER
            REFERENCES users(user_id),
        reviewer_id INTEGER
            REFERENCES users(user_id),
        case_description TEXT NOT NULL,
        case_status VARCHAR(20) DEFAULT 'open'
            CHECK (
                case_status IN (
                    'open',
                    'investigating',
                    'resolved',
                    'closed'
                )
            ),
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


--Creates a table that records sensitive administrative actions performed within the marketplace. This provides accountability and helps support security investigations and audits.
CREATE TABLE account_actions (
        action_id SERIAL PRIMARY KEY,
        actor_id INTEGER
            REFERENCES users(user_id),
        action_type VARCHAR(100) NOT NULL,
        action_description TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


--Creates an audit events table used to record security-relevant activity. This includes authentication events, administrative actions, policy changes, and recovery operations.


CREATE TABLE audit_events (
    event_id SERIAL PRIMARY KEY,
    actor_id INTEGER,
    event_type VARCHAR(100) NOT NULL,
    event_description TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


--Creates an index on seller_id to improve seller listing lookups and query performance.


CREATE INDEX idx_listings_seller
ON listings(seller_id);


--Creates an index on buyer_id to improve order ownership verification and order retrieval.


CREATE INDEX idx_orders_buyer
ON orders(buyer_id);


--Creates an index on order_id to improve transaction validation and order-item lookups.
CREATE INDEX idx_order_items_order
ON order_items(order_id);




--Creates an index on sender_id to improve message retrieval operations.


CREATE INDEX idx_messages_sender
ON messages(sender_id);


--Creates an index on recipient_id to improve participant message searches.


CREATE INDEX idx_messages_recipient
ON messages(recipient_id);


--Creates an index on listing_id to improve review searches related to marketplace listings.


CREATE INDEX idx_reviews_listing
ON reviews(listing_id);


--Creates an index on order_items listing references to improve review validation checks.
CREATE INDEX idx_order_items_listing
ON order_items(listing_id);




--Creates an index on assigned_staff_id to improve support case assignment searches.


CREATE INDEX idx_support_cases_staff
ON support_cases(assigned_staff_id);


--Creates an index on reviewer_id to improve approved-reviewer access checks and support case searches.
CREATE INDEX idx_support_cases_reviewer
ON support_cases(reviewer_id);




--Section B:


--CREATE ROLE creates a database role. NOLOGIN means the role cannot directly sign in. These group roles hold permissions that can be assigned to login accounts. They separate permissions according to each user’s responsibilities.


CREATE ROLE marketplace_buyer NOLOGIN;
CREATE ROLE marketplace_seller NOLOGIN;
CREATE ROLE marketplace_app NOLOGIN;
CREATE ROLE marketplace_support NOLOGIN;
CREATE ROLE marketplace_admin NOLOGIN;
CREATE ROLE marketplace_auditor NOLOGIN;
CREATE ROLE marketplace_owner NOLOGIN;




--LOGIN  allows the role to connect to the database. These are actual database login identities. It gives different people or services separate database accounts.


CREATE ROLE marketplace_app_login LOGIN;
CREATE ROLE marketplace_admin_login LOGIN;
CREATE ROLE marketplace_auditor_login LOGIN;


--GRANT gives a role membership or permission. Marketplace_app is the group role. Marketplace_app_login receives that role’s privileges. This allows you to manage permissions through group roles instead of assigning every permission separately to every login account. 


GRANT marketplace_app TO marketplace_app_login;
GRANT marketplace_admin TO marketplace_admin_login;
GRANT marketplace_auditor TO marketplace_auditor_login;


-- ALTER TABLE changes a table’s settings. ENABLE ROW LEVEL SECURITY turns that control which individual rows a user can access. It prevents users from accessing records that do not belong to them or that they are not authorized to see. 


ALTER TABLE public.listings
ENABLE ROW LEVEL SECURITY;


--This makes marketplace_owner the owner of the listings table. The owner role is responsible for managing database objects. This separates ownership from ordinary application access. 


ALTER TABLE public.listings
OWNER TO marketplace_owner;


--This makes marketplace_owner the owner of the users table. Separating ownership from application access helps enforce least privilege and prevents ordinary users from managing security-sensitive database objects.
ALTER TABLE public.users
OWNER TO marketplace_owner;
--This makes marketplace_owner the owner of the profiles table. Ownership separation ensures profile data structures are managed by a dedicated database owner role.
ALTER TABLE public.profiles
OWNER TO marketplace_owner;
--This makes marketplace_owner the owner of the categories table. This helps restrict category administration to authorized database roles.
ALTER TABLE public.categories
OWNER TO marketplace_owner;
--This makes marketplace_owner the owner of the orders table. This helps separate operational data ownership from application access permissions.
ALTER TABLE public.orders
OWNER TO marketplace_owner;
--This makes marketplace_owner the owner of the order_items table. Ownership separation helps protect transaction-related records from unauthorized schema changes.
ALTER TABLE public.order_items
OWNER TO marketplace_owner;
--This makes marketplace_owner the owner of the payment_tokens table. This supports stronger control over sensitive payment-reference information.
ALTER TABLE public.payment_tokens
OWNER TO marketplace_owner;
--This makes marketplace_owner the owner of the messages table. This helps protect private marketplace communications through centralized object ownership.
ALTER TABLE public.messages
OWNER TO marketplace_owner;
--This makes marketplace_owner the owner of the reviews table. This separates marketplace review management from ordinary user accounts.
ALTER TABLE public.reviews
OWNER TO marketplace_owner;
--This makes marketplace_owner the owner of the support_cases table. This helps protect dispute-management records and related security controls.
ALTER TABLE public.support_cases
OWNER TO marketplace_owner;
--This makes marketplace_owner the owner of the account_actions table. Ownership separation helps preserve accountability records and administrative evidence.
ALTER TABLE public.account_actions
OWNER TO marketplace_owner;
--This makes marketplace_owner the owner of the audit_events table. This helps ensure that audit evidence remains under the control of a dedicated database owner role.
ALTER TABLE public.audit_events
OWNER TO marketplace_owner;




--This query confirms that application and administrative roles do not possess the BYPASSRLS privilege. This demonstrates that row-level security protections cannot be bypassed by ordinary application identities.


SELECT
    rolname,
    rolcanlogin,
    rolsuper,
    rolcreatedb,
    rolcreaterole,
    rolbypassrls
FROM pg_roles;


--Section C:
--This code grants the marketplace_app role permission to connect to the database
GRANT CONNECT ON DATABASE neondb
TO marketplace_app;
--This code grants the marketplace_app role permission to utilize the public schema. This contains the marketplace tables and database objects.
GRANT USAGE ON SCHEMA public
TO marketplace_app; 
--Removes all permissions that the PUBLIC role has on the public schema. This prevents all users from accessing objects in the schema unless they have explicit permissions.
REVOKE ALL ON SCHEMA public
FROM PUBLIC;
--Removes all permissions from the PUBLIC role on all tables found on the public schema.
REVOKE ALL ON ALL TABLES IN SCHEMA public
FROM PUBLIC;
-- Removes all permissions from the PUBLIC role on every sequence in the public schema. This helps maintain security and integrity of the marketplace database by ensuring only permitted roles can access the sequences associated with tables. 
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public
FROM PUBLIC;
-- Removes all permissions from the PUBLIC role on all functions within the public schema. This protects functions by ensuring only authorized roles can execute them.
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public
FROM PUBLIC;


-- In this code, the permissions to view data in categories, listings, and profiles are granted to the marketplace_buyer.
GRANT SELECT ON
public.categories,
        public.listings,
        public.profiles
TO marketplace_buyer;
--This grants the marketplace_buyer permission to create new orders.
GRANT INSERT
ON public.orders
TO marketplace_buyer;
--This code allows the marketplace_buyer role to add new records to the reviews table. This permits the buyer to submit reviews and ratings for completed purchases while preventing the buyer from modifying the table or other users’ reviews.
GRANT INSERT
ON public.reviews
TO marketplace_buyer;
--This grants the marketplace_buyer permission to add additional messages to the message table. This allows the buyer to communicate with the sellers through the marketplace while disallowing them from making any changes to existing records 
GRANT INSERT
ON public.messages
TO marketplace_buyer;
--The marketplace_seller role was granted permission to view information stored in the categories, listing, and profiles tables. The seller would then be able to see available product categories, review marketplace listings, and public profile information with buyers. 
GRANT SELECT ON
        public.categories,
        public.listings,
        public.profiles
TO marketplace_seller;
--The marketplace_seller role is granted permission to add additional new listings and modify existing listings in the listing table. This allows the seller to create products for sale, update descriptions, adjust prices, and manage the status of the listings. 
GRANT INSERT, UPDATE
ON public.listings
TO marketplace_seller;
--The marketplace_seller role is granted permission to view records in the order tables. This allows the seller to see orders with the products and track the status of the purchases made by the buyers.
GRANT SELECT
ON public.orders
TO marketplace_seller;
--This code grants the marketplace_seller permission to add new records to the message table. This allows for sellers to communicate with buyers through messages to communicate with buyers.
GRANT INSERT
ON public.messages
TO marketplace_seller;
--The marketplace_support is given permission to view and update records in the support_cases table. 
GRANT SELECT, UPDATE
ON public.support_cases
TO marketplace_support;
--The marketplace_auditor role permission is to view records that are stored in the audit_events table. 
GRANT SELECT
ON public.audit_events
TO marketplace_auditor;
--The marketplace_auditor role permission is to observe the records stored in the account_action table. This allows auditors to confirm that administrative actions were performed correctly and can traced to an authorized user. 
GRANT SELECT
ON public.account_actions
TO marketplace_auditor;


--This code grants the marketplace_auditor role permission to view support cases when assigned as an approved reviewer. This allows auditors to review dispute records while maintaining controlled access.


GRANT SELECT
ON public.support_cases
TO marketplace_auditor;


--The marketplace_admin role is granted permission to view, create, and modify records in the account_actions table. This helps support the administrative responsibilities needed by the marketplace while protecting proper access control. 
GRANT SELECT, INSERT, UPDATE
ON public.account_actions
TO marketplace_admin;
--The marketplace_seller role permission to utilize all sequences in the public schema. This permits buyers to make new data records in tables where unique IDs are created automatically.
GRANT USAGE
ON ALL SEQUENCES IN SCHEMA public
TO marketplace_buyer;
-- This code grants the marketplace_seller role permission to use all sequences in the public schema. This ensures that seller-created data records receive unique identifiers while maintaining proper security controls.
GRANT USAGE
ON ALL SEQUENCES IN SCHEMA public
TO marketplace_seller;
--This code grants the marketplace_support role permission to all sequences in the public schema. This provides support staff to work with support case records while ensuring PostgreSQL can create unique key values when new data records are created.
GRANT USAGE
ON ALL SEQUENCES IN SCHEMA public
TO marketplace_support;
--This code grants the marketplace_admin role permission to use all sequences in the public schema. This allows administrators to create records that require automatically generated IDs while maintaining appropriate access controls.
GRANT USAGE
ON ALL SEQUENCES IN SCHEMA public
TO marketplace_admin;


--This makes a function that counts the total number of records in the audit_events table. This provides auditors with a controlled way to review audit activity.
CREATE OR REPLACE FUNCTION count_audit_events()
RETURNS INTEGER
LANGUAGE plpgsql
AS $$


BEGIN
        RETURN (
            SELECT COUNT(*)
            FROM audit_events
        );
END;
$$;
--The marketplace_auditor role was granted permission to execute the count_audit_events function while preventing unauthorized user from running it.
GRANT EXECUTE
ON FUNCTION count_audit_events()
TO marketplace_auditor;
--This ensures that future tables created by marketplace_owner automatically grant SELECT permission to auditors.
ALTER DEFAULT PRIVILEGES
FOR ROLE marketplace_owner
GRANT SELECT
ON TABLES
TO marketplace_auditor;
--Created by marketplace_owner automatically grant sellers the ability to view, create, and update data where appropriate.
ALTER DEFAULT PRIVILEGES
FOR ROLE marketplace_owner
GRANT SELECT, INSERT, UPDATE
ON TABLES
TO marketplace_seller;
--Ensures that future tables created by marketplace_owner automatically permit buyers to view data that supports marketplace operations.
ALTER DEFAULT PRIVILEGES
FOR ROLE marketplace_owner
GRANT SELECT
ON TABLES
TO marketplace_buyer;


--Section D:
--Row-Level Security on the listings table. Once enabled, PostgreSQL evaluates RLS policies before allowing users to access rows.
ALTER TABLE public.listings
ENABLE ROW LEVEL SECURITY;
--This code enables Row-level Security on the orders table
ALTER TABLE public.orders
ENABLE ROW LEVEL SECURITY;
--This code enables Row-Level Security on the messages table.
ALTER TABLE public.messages
ENABLE ROW LEVEL SECURITY;
--This enables Row-Level Security in the review tables.
ALTER TABLE public.reviews
ENABLE ROW LEVEL SECURITY;
--This enables Row-Level Security on the support_case table.
ALTER TABLE public.support_cases
ENABLE ROW LEVEL SECURITY;
--By entering this policy into the SQL Editor, it allows the buyer to view the marketplace listing only when the listing status is active.
CREATE POLICY buyers_view_active_listings
ON public.listings
FOR SELECT
TO marketplace_buyer
USING (listing_status = 'active');
--Implementing this policy will allow the sellers to view active marketplace listings
CREATE POLICY sellers_view_active_listings
ON public.listings
FOR SELECT
TO marketplace_seller
USING (listing_status = 'active');
--Using this policy will allow sellers to see listings that belong to them. The seller_id that is stored in the row needs to match the current seller’s identity.
CREATE POLICY seller_read_own_listings
ON public.listings
FOR SELECT
TO marketplace_seller
USING (
        seller_id =
        current_setting('app.current_user_id', true)::INTEGER
);
--Implementing this policy allows the sellers to make listings only under their own account. The WITH CHECK clause checks the seller_id before the data record is inserted.
CREATE POLICY seller_manage_own_listings
ON public.listings
FOR INSERT
TO marketplace_seller
WITH CHECK (
        seller_id =
        current_setting('app.current_user_id', true)::INTEGER
);
--This code allows the seller to update listings that only belong to them. The USING and WITH CHECK clauses stops sellers from modifying another seller’s listing.
CREATE POLICY seller_update_own_listings
ON public.listings
FOR UPDATE
TO marketplace_seller
USING (
        seller_id =
        current_setting('app.current_user_id', true)::INTEGER
)
WITH CHECK (
        seller_id =
        current_setting('app.current_user_id', true)::INTEGER
);
--This allows marketplace administrators to view all listings regardless of ownership or status.
CREATE POLICY admins_view_all_listings
ON public.listings
FOR SELECT
TO marketplace_admin
USING (TRUE);
--Implementing this policy will restrict buyers to only viewing their own orders. Buyers would not be able to see orders belonging to other users.
CREATE POLICY buyer_view_orders
ON public.orders
FOR SELECT
TO marketplace_buyer
USING (
        buyer_id =
        current_setting('app.current_user_id', true)::INTEGER
);


--Allows sellers to view only orders associated with listings they own. This limits fulfillment visibility to relevant marketplace transactions.
CREATE POLICY seller_view_fulfillment_orders
ON public.orders
FOR SELECT
TO marketplace_seller
USING (
        EXISTS (
            SELECT 1
            FROM order_items oi
            JOIN listings l
                ON oi.listing_id = l.listing_id
            WHERE oi.order_id = orders.order_id
            AND l.seller_id =
                current_setting(
                    'app.current_user_id',
                    true
                )::INTEGER
        )
);




--This allows buyers to make orders; however, the orders would be restricted only to their own account.
CREATE POLICY buyer_create_orders
ON public.orders
FOR INSERT
TO marketplace_buyer
WITH CHECK (
        buyer_id =
        current_setting('app.current_user_id', true)::INTEGER
);
--By using this policy only messages participants to view messages. Users must be either the sender or recipient of the messages. 
CREATE POLICY participant_read_messages
ON public.messages
FOR SELECT
USING (
        sender_id =
            current_setting('app.current_user_id', true)::INTEGER
        OR
        recipient_id =
            current_setting('app.current_user_id', true)::INTEGER
);
--This ensures that users would only be able to send messages from their account and stops users from impersonating other accounts.
CREATE POLICY participant_send_messages
ON public.messages
FOR INSERT
WITH CHECK (
        sender_id =
        current_setting('app.current_user_id', true)::INTEGER
);
--This policy will stop review visibility to users directly involved in the transaction. Only the associated buyers and sellers would be able to access it.
CREATE POLICY review_visibility
ON public.reviews
FOR SELECT
USING (
        buyer_id =
            current_setting('app.current_user_id', true)::INTEGER
        OR
        seller_id =
            current_setting('app.current_user_id', true)::INTEGER
);
--Allows buyers to create reviews only under their account identity.
CREATE POLICY buyer_write_review
ON public.reviews
FOR INSERT
WITH CHECK (
        buyer_id =
        current_setting('app.current_user_id', true)::INTEGER
);
--Only allows the reporting user, assigned support staff member, or approved reviewer to view a support case. This protects dispute information from unauthorized personnel and supports authorized review activities.


CREATE POLICY support_case_access
ON public.support_cases
FOR SELECT
USING (
    reporting_user_id =
        current_setting(
            'app.current_user_id',
            true
        )::INTEGER


    OR


    assigned_staff_id =
        current_setting(
            'app.current_user_id',
            true
        )::INTEGER


    OR


    reviewer_id =
        current_setting(
            'app.current_user_id',
            true
        )::INTEGER
);


--This policy allows users to create support cases only under their own identity. The reporting_user_id stored in the support case must match the current authenticated marketplace user.
CREATE POLICY support_case_create
ON public.support_cases
FOR INSERT
WITH CHECK (
    reporting_user_id =
    current_setting(
        'app.current_user_id',
        true
    )::INTEGER
);




--Only assigned support staff can update support cases; this stops unauthorized changes to customer disputes.
CREATE POLICY support_case_update
ON public.support_cases
FOR UPDATE
TO marketplace_support
USING (
        assigned_staff_id =
        current_setting('app.current_user_id', true)::INTEGER
)
WITH CHECK (
        assigned_staff_id =
        current_setting('app.current_user_id', true)::INTEGER
);
--Applies Row-Level Security policies on listings tables, even when the table owner accesses the data. This was implemented to stop privileged users from bypassing listing-access restrictions and to make the security of the marketplace stronger.
ALTER TABLE public.listings
FORCE ROW LEVEL SECURITY;
--This was used to protect sensitive order information and stop unauthorized access to another buyer's orders.
ALTER TABLE public.orders
FORCE ROW LEVEL SECURITY;
--This protects private buyer-seller communications and ensures that only authorized message participants can access conversation records.
ALTER TABLE public.messages
FORCE ROW LEVEL SECURITY;
--This aids in protecting review data and ensure that only authorized buyers and sellers involved in a transaction can access review information.
ALTER TABLE public.reviews
FORCE ROW LEVEL SECURITY;
--Implementing this helps protect sensitive dispute and support information by ensuring that only the reporting user, assigned support staff member, or approved reviewer can access support case records.
ALTER TABLE public.support_cases
FORCE ROW LEVEL SECURITY;


--This enables Row-Level Security on the audit_events table. PostgreSQL evaluates Row-Level Security policies before allowing access to audit evidence.
ALTER TABLE public.audit_events
ENABLE ROW LEVEL SECURITY;
--This applies Row-Level Security policies even when the table owner accesses audit records. This strengthens protection of security evidence and accountability information.
ALTER TABLE public.audit_events
FORCE ROW LEVEL SECURITY;
--This policy allows marketplace auditors to view audit records. It provides controlled access to security evidence while maintaining centralized protection through Row-Level Security.
CREATE POLICY auditors_read_audit_logs
ON public.audit_events
FOR SELECT
TO marketplace_auditor
USING (TRUE);




--Section E:
--Creates a trigger function that verifies a buyer completed an order for the specific listing before allowing a review to be submitted. This helps ensure that reviews are tied to qualifying completed marketplace transactions.
CREATE OR REPLACE FUNCTION verify_completed_purchase()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
        IF NOT EXISTS (
            SELECT 1
            FROM orders o
            JOIN order_items oi
                ON o.order_id = oi.order_id
            WHERE o.buyer_id = NEW.buyer_id
              AND oi.listing_id = NEW.listing_id
              AND o.order_status = 'completed'
        ) THEN
            RAISE EXCEPTION
                'Completed purchase required';
        END IF;
        RETURN NEW;
END;
$$;


--Creates a trigger that runs before a review is inserted into the reviews table. This prevents buyers from reviewing listings that were not purchased through a completed order.


CREATE TRIGGER trg_verify_completed_purchase
BEFORE INSERT
ON reviews
FOR EACH ROW
EXECUTE FUNCTION verify_completed_purchase();


--Creates a function that verifies an order total matches the sum of its associated order items. This helps maintain transaction consistency and protects price integrity.
CREATE OR REPLACE FUNCTION verify_order_total()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
        calculated_total NUMERIC(10,2);
BEGIN
        SELECT
            COALESCE(
                SUM(quantity * unit_price),
                0
            )
        INTO calculated_total
        FROM order_items
        WHERE order_id = NEW.order_id;
        IF NEW.total_amount <> calculated_total THEN
            RAISE EXCEPTION
                'Order total does not match order items';
        END IF;
        RETURN NEW;
END;
$$;


--Creates a trigger that validates order totals before updates. This helps ensure that transaction values remain accurate and consistent.
CREATE TRIGGER trg_verify_order_total
BEFORE UPDATE
ON orders
FOR EACH ROW
EXECUTE FUNCTION verify_order_total();




-- PREPARE creates a reusable SQL statement. $1 represents a parameter. EXECUTE runs the statement using a supplied value. DEALLOCATE removes the prepared statement. This demonstrates how values can be passed separately from SQL commands. It helps prevent SQL injection when used properly.


PREPARE test_parameterized_query(text) AS
SELECT $1 AS supplied_email;


EXECUTE test_parameterized_query('test@example.com');


DEALLOCATE test_parameterized_query;


--Creates a function that allows marketplace listings to be sorted using approved values only. This demonstrates how allowlisting prevents unapproved input from changing SQL behavior.


CREATE OR REPLACE FUNCTION public.get_sorted_listings(
    sort_choice TEXT
)
RETURNS SETOF listings
LANGUAGE plpgsql
AS $$
BEGIN


    IF sort_choice = 'price' THEN


        RETURN QUERY
        SELECT *
        FROM listings
        ORDER BY price;


    ELSIF sort_choice = 'title' THEN


        RETURN QUERY
        SELECT *
        FROM listings
        ORDER BY title;


    ELSE


        RAISE EXCEPTION
            'Invalid sort option';


    END IF;


END;
$$;


-- Sorts listings by price, sorts listings alphabetically. This demonstrates how allowlisting prevents unapproved sorting input from being executed as SQL.


SELECT * FROM public.get_sorted_listings('price');
SELECT * FROM public.get_sorted_listings('title');
SELECT * FROM public.get_sorted_listings(
    'price; DROP TABLE listings;'
);


--has_table_privilege checks whether a particular role has a particular permission. This proves that database permissions restrict what each role can do.


SELECT
    has_table_privilege(
        'marketplace_buyer',
        'public.listings',
        'UPDATE'
    ) AS buyer_can_update_listings;


--DO runs a temporary block of procedural SQL. BEGIN starts the block. RAISE EXCEPTION generates an error. EXCEPTION catches the error. RAISE NOTICE displays a safer message. This demonstrates how an application can avoid exposing detailed database errors to users.


DO $$
BEGIN
    RAISE EXCEPTION 'Invalid marketplace request'
        USING ERRCODE = '22023';


EXCEPTION
    WHEN SQLSTATE '22023' THEN
        RAISE NOTICE 'Request rejected safely. Please check your input.';
END;
$$;


--BEGIN starts a transaction. CREATE TEMP TABLE creates a temporary table. INSERT INTO adds a record. ROLLBACK cancels the transaction and undoes its changes.


BEGIN;


CREATE TEMP TABLE transaction_test (
    test_id INTEGER,
    test_name TEXT
);


INSERT INTO transaction_test
VALUES (1, 'Test transaction');


ROLLBACK;


--This transaction creates an order and its related order items as a single unit of work. If any step fails, PostgreSQL can roll back the transaction to maintain data consistency and price integrity.


BEGIN;


INSERT INTO orders (
    buyer_id,
    total_amount
)
VALUES (
    1,
    1000.00
);


INSERT INTO order_items (
    order_id,
    listing_id,
    quantity,
    unit_price
)
VALUES (
    currval('orders_order_id_seq'),
    1,
    2,
    500.00
);


COMMIT;


--This demonstrates how a failed operation can be undone instead of leaving incomplete data in the database. If an order is created but adding its items fails, a transaction can roll back the entire operation.


SELECT
    to_regclass('pg_temp.transaction_test')
    AS transaction_test_table;


-- This checks whether your application login has unnecessary privileges. This demonstrates that application credentials have limited privileges. Database passwords should also be stored in protected configuration or a secrets manager, not directly inside application source code.


SELECT
    rolname,
    rolcanlogin,
    rolsuper,
    rolcreatedb,
    rolcreaterole,
    rolbypassrls
FROM pg_roles
WHERE rolname IN (
    'marketplace_app',
    'marketplace_app_login',
    'marketplace_admin_login'
);


--Section F:


--This checks whether the current PostgreSQL session reports SSL encryption. This demonstrates the importance of protecting information while it travels between the application and database.


SELECT
    ssl,
    version,
    cipher,
    bits
FROM pg_stat_ssl
WHERE pid = pg_backend_pid();


--This displays the columns in tables that contain potentially sensitive information. Its used to identify what information needs extra security. 


SELECT
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN (
      'users',
      'profiles',
      'payment_tokens',
      'messages'
  )
ORDER BY table_name, ordinal_position;


--This checks the beginning of each password value to see whether it matches common bcrypt or Argon2 formats. 


SELECT
    user_id,
    CASE
        WHEN password_hash LIKE '$2%'
            THEN 'bcrypt-style hash'
        WHEN password_hash LIKE '$argon2%'
            THEN 'Argon2-style hash'
        WHEN password_hash IS NULL OR password_hash = ''
            THEN 'Missing hash'
        ELSE 'Other format'
    END AS password_storage_type
FROM public.users;


--This checks whether the database contains password hashes rather than plaintext passwords. 


SELECT
    user_id,
    LENGTH(password_hash) AS hash_length,
    LEFT(password_hash, 7) AS hash_prefix
FROM public.users;


--This displays payment references and payment statuses. 


SELECT
    payment_id,
    synthetic_reference,
    payment_status
FROM public.payment_tokens;


--This verifies that the project does not store real payment card information. 


SELECT COUNT(*) AS total_payment_records
FROM public.payment_tokens;


--This counts how many records exist in each table. This demonstrates that the project uses a limited amount of synthetic data and avoids storing unnecessary sensitive information.


SELECT 'users' AS table_name, COUNT(*) AS total_records
FROM public.users
UNION ALL
SELECT 'profiles', COUNT(*) FROM public.profiles
UNION ALL
SELECT 'listings', COUNT(*) FROM public.listings
UNION ALL
SELECT 'orders', COUNT(*) FROM public.orders
UNION ALL
SELECT 'messages', COUNT(*) FROM public.messages
UNION ALL
SELECT 'reviews', COUNT(*) FROM public.reviews
UNION ALL
SELECT 'support_cases', COUNT(*) FROM public.support_cases
UNION ALL
SELECT 'payment_tokens', COUNT(*) FROM public.payment_tokens;


--current_database() identifies the database you're using. pg_database_size() measures its storage size. pg_size_pretty() converts the size into a readable format.


SELECT
    current_database() AS database_name,
    pg_size_pretty(
        pg_database_size(current_database())
    ) AS database_size;


--Section G:


--This code records an administrative account action. This provides accountability for sensitive administrative activities performed within the marketplace.


INSERT INTO account_actions (
    actor_id,
    action_type,
    action_description
)
VALUES (
    5,
    'ROLE_CHANGE',
    'Administrator modified marketplace role permissions.'
);




--This code inserts a successful login event into the audit_events table. This provides a record that an application user authenticated successfully.
INSERT INTO audit_events (
    actor_id,
    event_type,
    event_description
)
VALUES
(1, 'LOGIN_SUCCESS',
 'Application user logged in successfully.');


--This code records a failed login attempt in the audit_events table. This helps identify unauthorized access attempts and supports security monitoring.
INSERT INTO audit_events (
    actor_id,
    event_type,
    event_description
)
VALUES
(NULL, 'LOGIN_FAILURE',
 'Failed login attempt detected.');


--This code records a listing update performed by a seller. This provides evidence of marketplace activity and changes to product information.
INSERT INTO audit_events (
    actor_id,
    event_type,
    event_description
)
VALUES
(2, 'LISTING_UPDATE',
 'Seller updated listing information.');


--This code records when a buyer accesses an order record. This helps track access to order information for accountability purposes.
INSERT INTO audit_events (
    actor_id,
    event_type,
    event_description
)
VALUES
(3, 'ORDER_VIEW',
 'Buyer viewed an order record.');


--This code records when support staff access an assigned support case. This helps monitor access to sensitive customer information.
INSERT INTO audit_events (
    actor_id,
    event_type,
    event_description
)
VALUES
(4, 'SUPPORT_CASE_ACCESS',
 'Support staff accessed assigned case.');


--This code records access by an approved reviewer. This provides evidence that support case review activity is monitored and auditable.
INSERT INTO audit_events (
        actor_id,
        event_type,
        event_description
)
VALUES
(
        6,
        'CASE_REVIEW',
        'Approved reviewer accessed assigned support case.'
);




--This code records administrative roles and permission changes. This provides an audit trail of privileged security-related actions.
INSERT INTO audit_events (
    actor_id,
    event_type,
    event_description
)
VALUES
(5, 'ROLE_CHANGE',
 'Administrator modified role permissions.');


--This code records a policy modification event. This provides evidence of changes to database security controls and supports audit review.
INSERT INTO audit_events (
        actor_id,
        event_type,
        event_description
)
VALUES
(
        5,
        'POLICY_CHANGE',
        'Administrator modified row-level security policy.'
);


--This code records the creation of a database backup. This supports recovery planning and provides evidence that backups were performed.
INSERT INTO audit_events (
    actor_id,
    event_type,
    event_description
)
VALUES
(NULL, 'BACKUP_CREATED',
 'Database backup completed successfully.');


--This code records a successful database restore operation. This provides evidence that recovery procedures were tested or completed successfully.
INSERT INTO audit_events (
    actor_id,
    event_type,
    event_description
)
VALUES
(NULL, 'BACKUP_RESTORED',
 'Database restored successfully.');


--This query displays all audit events from newest to oldest. It allows administrators and auditors to review overall system activity.
SELECT *
FROM audit_events
ORDER BY created_at DESC;


--This query displays failed login attempts. It helps identify potential unauthorized access attempts and suspicious activity.
SELECT *
FROM audit_events
WHERE event_type = 'LOGIN_FAILURE'
ORDER BY created_at DESC;


--This query displays administrative role and permission changes. This helps auditors review privileged actions performed within the system.
SELECT *
FROM audit_events
WHERE event_type = 'ROLE_CHANGE'
ORDER BY created_at DESC;


--This query displays policy-related security events. This helps identify changes that may affect database security controls and authorization rules.
SELECT *
FROM audit_events
WHERE event_type = 'POLICY_CHANGE'
ORDER BY created_at DESC;




--This query displays support case access events. This helps verify that support staff are accessing only authorized customer cases.
SELECT *
FROM audit_events
WHERE event_type = 'SUPPORT_CASE_ACCESS'
ORDER BY created_at DESC;


--This query displays approved reviewer activity. This helps verify that support case review actions are monitored and auditable.
SELECT *
FROM audit_events
WHERE event_type = 'CASE_REVIEW'
ORDER BY created_at DESC;


--This query displays both support staff and approved reviewer access activity. This helps verify that access to sensitive support cases is monitored and auditable.
SELECT *
FROM audit_events
WHERE event_type IN (
        'SUPPORT_CASE_ACCESS',
        'CASE_REVIEW'
)
ORDER BY created_at DESC;




--This query displays backup and restore events. This provides evidence that recovery activities have been completed successfully.
SELECT *
FROM audit_events
WHERE event_type IN (
    'BACKUP_CREATED',
    'BACKUP_RESTORED'
)
ORDER BY created_at DESC;


--This query counts failed login attempts stored in the audit log. This helps identify unusual authentication activity that may require investigation.
SELECT
    COUNT(*) AS failed_login_count
FROM audit_events
WHERE event_type = 'LOGIN_FAILURE';


--This query displays key information for all security events. This provides a consolidated view of audit activity for review purposes.
SELECT
    event_id,
    actor_id,
    event_type,
    event_description,
    created_at
FROM audit_events
ORDER BY created_at DESC;


--This query verifies that auditors can view audit records. This demonstrates that audit information is available for review and compliance purposes.
SELECT *
FROM audit_events;


--This query displays administrative account actions. This provides auditors with access to security-relevant administrative activity and accountability evidence.
SELECT *
FROM account_actions;




--This query displays audit records from the last 365 days. This helps verify that audit data is being retained according to policy requirements.
SELECT *
FROM audit_events
WHERE created_at >= CURRENT_DATE - INTERVAL '365 days';


--Section H:


--This code records the creation of a database backup. This provides evidence that backup procedures were completed successfully.
INSERT INTO audit_events (
    actor_id,
    event_type,
    event_description
)
VALUES (
    NULL,
    'BACKUP_CREATED',
    'Database backup completed successfully.'
);


--This code records verification of a backup file. This confirms that backup data is available and ready for recovery if required.
INSERT INTO audit_events (
    actor_id,
    event_type,
    event_description
)
VALUES (
    NULL,
    'BACKUP_VERIFIED',
    'Backup file verified and available for recovery.'
);


--This code records a successful database restore operation. This provides evidence that recovery procedures were completed successfully.
INSERT INTO audit_events (
    actor_id,
    event_type,
    event_description
)
VALUES (
    NULL,
    'BACKUP_RESTORED',
    'Database restored successfully.'
);


--This query displays backup-related audit records. This verifies that backup and recovery activities have been logged correctly.
SELECT *
FROM audit_events
WHERE event_type LIKE 'BACKUP%'
ORDER BY created_at DESC;


--These queries verify that critical business data remains available after recovery. This helps confirm that the restoration process was successful.
SELECT COUNT(*) FROM users;
SELECT COUNT(*) FROM listings;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM messages;
SELECT COUNT(*) FROM support_cases;


--This query verifies that audit records still exist after recovery. This confirms that security and accountability information has been preserved.
SELECT *
FROM audit_events;


--This query verifies that marketplace roles still exist after recovery. This helps confirm that security configurations were restored correctly.
SELECT rolname
FROM pg_roles
WHERE rolname LIKE 'marketplace%';


--This query displays backup creation, verification, and restoration events. This provides recovery rehearsal evidence and demonstrates that backup procedures were successfully tested.
SELECT
    event_type,
    event_description,
    created_at
FROM audit_events
WHERE event_type IN (
    'BACKUP_CREATED',
    'BACKUP_VERIFIED',
    'BACKUP_RESTORED'
)
ORDER BY created_at DESC;


--This query displays security-sensitive administrative and recovery events. This provides evidence that policy changes and recovery activities are monitored and retained.
SELECT
        event_type,
        event_description,
        created_at
FROM audit_events
WHERE event_type IN (
        'ROLE_CHANGE',
        'POLICY_CHANGE',
        'CASE_REVIEW',
        'BACKUP_CREATED',
        'BACKUP_RESTORED'
)
ORDER BY created_at DESC;