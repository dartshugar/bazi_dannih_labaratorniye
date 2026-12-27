-- Лабораторная работа №1. Базы данных
-- Вариант 5: Работа фирмы с поставщиками
-- Жуков Григорий | ПРИ-О-25/1

PRAGMA foreign_keys = ON;

CREATE TABLE country (
    country_id INTEGER PRIMARY KEY,
    country_name TEXT NOT NULL UNIQUE
);

CREATE TABLE supplier (
    supplier_id INTEGER PRIMARY KEY,
    supplier_name TEXT NOT NULL,
    country_id INTEGER NOT NULL,
    has_license INTEGER NOT NULL CHECK (has_license IN (0, 1)),
    FOREIGN KEY (country_id) REFERENCES country(country_id)
);

CREATE TABLE product (
    product_id INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL UNIQUE
);

CREATE TABLE supplier_product (
    supplier_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    purchase_price NUMERIC NOT NULL CHECK (purchase_price >= 0),
    PRIMARY KEY (supplier_id, product_id),
    FOREIGN KEY (supplier_id) REFERENCES supplier(supplier_id),
    FOREIGN KEY (product_id) REFERENCES product(product_id)
);

CREATE TABLE sale (
    sale_id INTEGER PRIMARY KEY,
    sale_date TEXT NOT NULL,
    tax_rate NUMERIC NOT NULL CHECK (tax_rate >= 0)
);

CREATE TABLE sale_item (
    sale_item_id INTEGER PRIMARY KEY,
    sale_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC NOT NULL CHECK (unit_price >= 0),
    discount NUMERIC NOT NULL DEFAULT 0 CHECK (discount >= 0 AND discount <= 100),
    FOREIGN KEY (sale_id) REFERENCES sale(sale_id),
    FOREIGN KEY (product_id) REFERENCES product(product_id)
);

CREATE TABLE transport_expense (
    expense_id INTEGER PRIMARY KEY,
    supplier_id INTEGER NOT NULL,
    sale_id INTEGER NOT NULL,
    expense_date TEXT NOT NULL,
    amount NUMERIC NOT NULL CHECK (amount >= 0),
    description TEXT,
    FOREIGN KEY (supplier_id) REFERENCES supplier(supplier_id),
    FOREIGN KEY (sale_id) REFERENCES sale(sale_id)
);

INSERT INTO country (country_id, country_name) VALUES
(1, 'Россия'), (2, 'Китай'), (3, 'Германия');

INSERT INTO supplier (supplier_id, supplier_name, country_id, has_license) VALUES
(1, 'ООО Альфа', 1, 1),
(2, 'Shenzhen Trade', 2, 1),
(3, 'Berlin Supply GmbH', 3, 0);

INSERT INTO product (product_id, product_name) VALUES
(1, 'Ноутбук'), (2, 'Монитор'), (3, 'Клавиатура'), (4, 'Мышь');

INSERT INTO supplier_product (supplier_id, product_id, purchase_price) VALUES
(1, 1, 52000), (1, 2, 12000), (2, 3, 1800), (3, 4, 950);

INSERT INTO sale (sale_id, sale_date, tax_rate) VALUES
(1, '2026-10-01', 20), (2, '2026-10-05', 20), (3, '2026-10-12', 20);

INSERT INTO sale_item (sale_item_id, sale_id, product_id, quantity, unit_price, discount) VALUES
(1, 1, 1, 2, 65000, 5), (2, 1, 2, 3, 16000, 0),
(3, 2, 3, 10, 2500, 10), (4, 3, 4, 15, 1400, 0);

INSERT INTO transport_expense (expense_id, supplier_id, sale_id, expense_date, amount, description) VALUES
(1, 1, 1, '2026-10-01', 3500, 'Доставка ноутбуков'),
(2, 1, 1, '2026-10-01', 1800, 'Доставка мониторов'),
(3, 2, 2, '2026-10-05', 2200, 'Международная доставка'),
(4, 3, 3, '2026-10-12', 900, 'Доставка аксессуаров');

-- Контроль ссылочной целостности:
PRAGMA foreign_key_check;

-- Пример итогового расчёта продаж:
SELECT s.sale_id, s.sale_date,
       SUM(si.quantity * si.unit_price * (1 - si.discount / 100.0)) AS subtotal,
       SUM(si.quantity * si.unit_price * (1 - si.discount / 100.0)) * s.tax_rate / 100.0 AS tax
FROM sale s
JOIN sale_item si ON si.sale_id = s.sale_id
GROUP BY s.sale_id, s.sale_date, s.tax_rate
ORDER BY s.sale_date;
