CREATE TABLE product_reference (
raw_item TEXT PRIMARY KEY,
standard_item TEXT
);
INSERT INTO product_reference (raw_item, standard_item) VALUES
('Juice', 'Juice'),
('Coffee', 'Coffee'),
('Salad', 'Salad'),
('Cake', 'Cake'),
('Sandwich', 'Sandwich'),
('Smoothie', 'Smoothie'),
('Cookie', 'Cookie'),
('Tea', 'Tea'),
('UNKNOWN', 'Unclassified'),
('NULL', 'Unclassified'),
('ERROR', 'Unclassified');
2. Location Reference
Keeps location values consistent.

CREATE TABLE location_reference (
raw_location TEXT PRIMARY KEY,
standard_location TEXT
);
INSERT INTO location_reference (raw_location, standard_location) VALUES
('Takeaway', 'Takeaway'),
('In-store', 'In-store'),
('UNKNOWN', 'Unclassified'),
('NULL', 'Unclassified'),
('ERROR', 'Unclassified');
3. Payment Method Reference
Standardises payment methods (e.g., case differences, invalid codes).

CREATE TABLE payment_reference (
raw_payment TEXT PRIMARY KEY,
standard_payment TEXT
);
INSERT INTO payment_reference (raw_payment, standard_payment) VALUES
('Cash', 'Cash'),
('CASH', 'Cash'),
('cash', 'Cash'),
('Card', 'Card'),
('CARD', 'Card'),
('card', 'Card'),
('MobilePay', 'MobilePay'),
('MOBILEPAY', 'MobilePay'),
('UNKNOWN', 'Unclassified'),
('NULL', 'Unclassified'),
('ERROR', 'Unclassified');