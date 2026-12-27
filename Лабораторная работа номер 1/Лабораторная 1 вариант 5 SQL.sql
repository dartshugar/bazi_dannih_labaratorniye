PRAGMA foreign_keys = ON;

CREATE TABLE country (
    country_id INTEGER PRIMARY KEY,
    country_name TEXT NOT NULL UNIQUE
);

CREATE TABLE supplier (
    supplier_id INTEGER PRIMARY KEY,
    supplier_name TEXT NOT NULL
);

CREATE TABLE product (
    product_id INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    country_id INTEGER NOT NULL,
    FOREIGN KEY (country_id) REFERENCES country(country_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE supplier_product (
    supplier_product_id INTEGER PRIMARY KEY,
    supplier_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    license_available INTEGER NOT NULL CHECK (license_available IN (0, 1)),
    UNIQUE (supplier_id, product_id),
    FOREIGN KEY (supplier_id) REFERENCES supplier(supplier_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (product_id) REFERENCES product(product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE sale (
    sale_id INTEGER PRIMARY KEY,
    sale_date TEXT NOT NULL CHECK (date(sale_date) IS NOT NULL)
);

CREATE TABLE sale_item (
    sale_item_id INTEGER PRIMARY KEY,
    sale_id INTEGER NOT NULL,
    supplier_product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC NOT NULL CHECK (unit_price >= 0),
    discount_percent NUMERIC NOT NULL DEFAULT 0
        CHECK (discount_percent >= 0 AND discount_percent <= 100),
    tax_percent NUMERIC NOT NULL DEFAULT 0
        CHECK (tax_percent >= 0 AND tax_percent <= 100),
    FOREIGN KEY (sale_id) REFERENCES sale(sale_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (supplier_product_id)
        REFERENCES supplier_product(supplier_product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE transport_expense (
    transport_expense_id INTEGER PRIMARY KEY,
    sale_item_id INTEGER NOT NULL,
    expense_amount NUMERIC NOT NULL CHECK (expense_amount >= 0),
    FOREIGN KEY (sale_item_id) REFERENCES sale_item(sale_item_id)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- Демонстрационные данные для проверки созданной структуры.
INSERT INTO country(country_id, country_name) VALUES
(1, 'Литва'), (2, 'Польша'), (3, 'Германия');

INSERT INTO supplier(supplier_id, supplier_name) VALUES
(1, 'UAB BaltSupply'),
(2, 'PolTrade Sp. z o.o.'),
(3, 'NordImport GmbH');

INSERT INTO product(product_id, product_name, country_id) VALUES
(1, 'Бумага офисная', 2),
(2, 'Картридж', 3),
(3, 'Папка архивная', 1),
(4, 'Маркер', 2);

INSERT INTO supplier_product(supplier_product_id, supplier_id, product_id, license_available) VALUES
(1, 1, 3, 1),
(2, 2, 1, 1),
(3, 3, 2, 0),
(4, 2, 4, 0);

INSERT INTO sale(sale_id, sale_date) VALUES
(1, '2026-10-12'), (2, '2026-10-28'), (3, '2026-11-03');

INSERT INTO sale_item(sale_item_id, sale_id, supplier_product_id, quantity, unit_price, discount_percent, tax_percent) VALUES
(1, 1, 2, 20, 4.50, 5, 21),
(2, 1, 3, 3, 38.00, 0, 21),
(3, 2, 4, 15, 1.20, 10, 21),
(4, 3, 1, 10, 2.00, 0, 21);

INSERT INTO transport_expense(transport_expense_id, sale_item_id, expense_amount) VALUES
(1, 1, 8.00), (2, 2, 12.00), (3, 3, 5.00), (4, 4, 3.50);
