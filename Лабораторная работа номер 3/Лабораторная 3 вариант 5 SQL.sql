-- Лабораторная работа №3. Вариант 5: «Работа фирмы с поставщиками»
-- СУБД: PostgreSQL
-- Студент: Жуков Григорий, группа ПРИ-О-25/1
-- Скрипт рассчитан на пустую базу PostgreSQL с доступом к схеме public.
-- Все таблицы предметной области соответствуют структуре ЛР1.

BEGIN;

-- Подготовка структуры PostgreSQL (эквивалент структуры предыдущей лабораторной).
CREATE TABLE IF NOT EXISTS country (
    country_id INTEGER PRIMARY KEY,
    country_name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS supplier (
    supplier_id INTEGER PRIMARY KEY,
    supplier_name VARCHAR(150) NOT NULL
);
CREATE TABLE IF NOT EXISTS product (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    country_id INTEGER NOT NULL REFERENCES country(country_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);
CREATE TABLE IF NOT EXISTS supplier_product (
    supplier_product_id INTEGER PRIMARY KEY,
    supplier_id INTEGER NOT NULL REFERENCES supplier(supplier_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    product_id INTEGER NOT NULL REFERENCES product(product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    license_available BOOLEAN NOT NULL,
    UNIQUE (supplier_id, product_id)
);
CREATE TABLE IF NOT EXISTS sale (
    sale_id INTEGER PRIMARY KEY,
    sale_date DATE NOT NULL
);
CREATE TABLE IF NOT EXISTS sale_item (
    sale_item_id INTEGER PRIMARY KEY,
    sale_id INTEGER NOT NULL REFERENCES sale(sale_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    supplier_product_id INTEGER NOT NULL REFERENCES supplier_product(supplier_product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),
    discount_percent NUMERIC(5,2) NOT NULL DEFAULT 0
        CHECK (discount_percent BETWEEN 0 AND 100),
    tax_percent NUMERIC(5,2) NOT NULL DEFAULT 0
        CHECK (tax_percent BETWEEN 0 AND 100)
);
CREATE TABLE IF NOT EXISTS transport_expense (
    transport_expense_id INTEGER PRIMARY KEY,
    sale_item_id INTEGER NOT NULL REFERENCES sale_item(sale_item_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    expense_amount NUMERIC(10,2) NOT NULL CHECK (expense_amount >= 0)
);

-- Пункт 1. INSERT: не менее 15 строк в каждой таблице.
INSERT INTO country(country_id, country_name) VALUES
(1,'Литва'),(2,'Польша'),(3,'Германия'),(4,'Латвия'),(5,'Эстония'),
(6,'Франция'),(7,'Италия'),(8,'Испания'),(9,'Чехия'),(10,'Словакия'),
(11,'Швеция'),(12,'Финляндия'),(13,'Дания'),(14,'Нидерланды'),(15,'Бельгия');

INSERT INTO supplier(supplier_id, supplier_name) VALUES
(1,'UAB BaltSupply'),(2,'PolTrade Sp. z o.o.'),(3,'NordImport GmbH'),
(4,'Riga Goods SIA'),(5,'Tallinn Supply OÜ'),(6,'France Office SAS'),
(7,'Italia Trade SRL'),(8,'Iberia Products SL'),(9,'Bohemia Market s.r.o.'),
(10,'Slovak Wholesale s.r.o.'),(11,'Svea Distribution AB'),(12,'Suomi Supply Oy'),
(13,'Danish Goods ApS'),(14,'Holland Trade BV'),(15,'Belgium Supply NV');

INSERT INTO product(product_id, product_name, country_id) VALUES
(1,'Бумага офисная',2),(2,'Картридж',3),(3,'Папка архивная',1),
(4,'Маркер',2),(5,'Ручка шариковая',4),(6,'Блокнот',5),
(7,'Степлер',6),(8,'Скрепки',7),(9,'Папка-регистратор',8),
(10,'Клей канцелярский',9),(11,'Ножницы',10),(12,'Конверты',11),
(13,'Карандаши',12),(14,'Линейка',13),(15,'Ежедневник',14);

INSERT INTO supplier_product(supplier_product_id, supplier_id, product_id, license_available) VALUES
(1,1,3,TRUE),(2,2,1,TRUE),(3,3,2,FALSE),(4,2,4,FALSE),(5,4,5,TRUE),
(6,5,6,TRUE),(7,6,7,FALSE),(8,7,8,TRUE),(9,8,9,TRUE),(10,9,10,FALSE),
(11,10,11,TRUE),(12,11,12,TRUE),(13,12,13,FALSE),(14,13,14,TRUE),(15,14,15,TRUE);

INSERT INTO sale(sale_id, sale_date) VALUES
(1,'2026-01-12'),(2,'2026-01-28'),(3,'2026-02-03'),(4,'2026-02-14'),
(5,'2026-03-05'),(6,'2026-03-19'),(7,'2026-04-02'),(8,'2026-04-17'),
(9,'2026-05-09'),(10,'2026-05-21'),(11,'2026-06-04'),(12,'2026-06-18'),
(13,'2026-07-07'),(14,'2026-07-22'),(15,'2026-08-11');

INSERT INTO sale_item(sale_item_id, sale_id, supplier_product_id, quantity, unit_price, discount_percent, tax_percent) VALUES
(1,1,2,20,4.50,5,21),(2,2,3,3,38.00,0,21),(3,3,4,15,1.20,10,21),
(4,4,1,10,2.00,0,21),(5,5,5,25,2.50,0,21),(6,6,6,12,3.50,5,21),
(7,7,7,8,6.90,0,21),(8,8,8,40,0.80,0,21),(9,9,9,6,5.50,7,21),
(10,10,10,18,1.60,0,21),(11,11,11,9,3.20,0,21),(12,12,12,30,0.25,0,21),
(13,13,13,14,1.10,2,21),(14,14,14,11,2.40,0,21),(15,15,15,5,8.00,10,21);

-- Пункт 2. UPDATE: три самостоятельных изменения данных.
UPDATE supplier SET supplier_name = 'UAB BaltSupply (обновлено)' WHERE supplier_id = 1;
UPDATE product SET product_name = 'Бумага офисная A4' WHERE product_id = 1;
UPDATE sale_item SET discount_percent = 8 WHERE sale_item_id = 6;

-- Пункт 3. INSERT ... SELECT: заполнение таблицы транспортных расходов
-- на основании строк таблицы sale_item.
INSERT INTO transport_expense(transport_expense_id, sale_item_id, expense_amount)
SELECT sale_item_id, sale_item_id, ROUND(quantity * unit_price * 0.10, 2)
FROM sale_item
ORDER BY sale_item_id;

-- Контроль количества строк после первичного заполнения.
SELECT 'country' AS table_name, COUNT(*) AS row_count FROM country
UNION ALL SELECT 'supplier', COUNT(*) FROM supplier
UNION ALL SELECT 'product', COUNT(*) FROM product
UNION ALL SELECT 'supplier_product', COUNT(*) FROM supplier_product
UNION ALL SELECT 'sale', COUNT(*) FROM sale
UNION ALL SELECT 'sale_item', COUNT(*) FROM sale_item
UNION ALL SELECT 'transport_expense', COUNT(*) FROM transport_expense
ORDER BY table_name;

-- Пункт 4. DELETE: удаление части строк из заполненной таблицы.
DELETE FROM transport_expense
WHERE transport_expense_id IN (14, 15)
RETURNING transport_expense_id, sale_item_id, expense_amount;

-- Пункт 5. DELETE ... RETURNING: удаление оставшихся строк
-- с выводом удаляемых значений.
DELETE FROM transport_expense
RETURNING transport_expense_id, sale_item_id, expense_amount;

-- Пункт 6. TRUNCATE: очистка другой таблицы.
-- CASCADE требуется, поскольку transport_expense ссылается на sale_item.
TRUNCATE TABLE sale_item RESTART IDENTITY CASCADE;

-- Пункт 7. Восстановление данных для следующей лабораторной работы.
-- Повторное выполнение исходного набора INSERT для sale_item.
INSERT INTO sale_item(sale_item_id, sale_id, supplier_product_id, quantity, unit_price, discount_percent, tax_percent) VALUES
(1,1,2,20,4.50,5,21),(2,2,3,3,38.00,0,21),(3,3,4,15,1.20,10,21),
(4,4,1,10,2.00,0,21),(5,5,5,25,2.50,0,21),(6,6,6,12,3.50,8,21),
(7,7,7,8,6.90,0,21),(8,8,8,40,0.80,0,21),(9,9,9,6,5.50,7,21),
(10,10,10,18,1.60,0,21),(11,11,11,9,3.20,0,21),(12,12,12,30,0.25,0,21),
(13,13,13,14,1.10,2,21),(14,14,14,11,2.40,0,21),(15,15,15,5,8.00,10,21);

-- Восстановление транспортных расходов из восстановленных строк sale_item.
INSERT INTO transport_expense(transport_expense_id, sale_item_id, expense_amount)
SELECT sale_item_id, sale_item_id, ROUND(quantity * unit_price * 0.10, 2)
FROM sale_item
ORDER BY sale_item_id;

-- Итоговая проверка: все семь таблиц заполнены по 15 строк.
SELECT 'country' AS table_name, COUNT(*) AS row_count FROM country
UNION ALL SELECT 'supplier', COUNT(*) FROM supplier
UNION ALL SELECT 'product', COUNT(*) FROM product
UNION ALL SELECT 'supplier_product', COUNT(*) FROM supplier_product
UNION ALL SELECT 'sale', COUNT(*) FROM sale
UNION ALL SELECT 'transport_expense', COUNT(*) FROM transport_expense
ORDER BY table_name;

COMMIT;
