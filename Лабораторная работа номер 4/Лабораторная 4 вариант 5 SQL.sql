-- Лабораторная работа №4. Вариант 5: «Работа фирмы с поставщиками»
-- Тема: SQL. Запросы (SELECT)
-- Выполнил: Жуков Григорий, группа ПРИ-О-25/1
-- СУБД: PostgreSQL
-- Предусловие: структура и данные семи таблиц созданы и заполнены по ЛР1–ЛР3.
-- Скрипт не изменяет исходные таблицы и данные; создаёт пять представлений
-- для индивидуальных запросов варианта и выполняет SELECT-запросы.

-- 1а. Числовые условия (>, <, =, BETWEEN): позиции с количеством 10–20,
-- ценой выше 1, скидкой меньше 10% и налогом 21%.
SELECT sale_item_id, quantity, unit_price, discount_percent, tax_percent
FROM sale_item
WHERE quantity BETWEEN 10 AND 20 AND unit_price > 1.00
  AND discount_percent < 10 AND tax_percent = 21;

-- 1б. Текстовые условия (LIKE, IN): товары с указанными фрагментами названия
-- и товары из выбранных стран.
SELECT p.product_id, p.product_name, c.country_name
FROM product p, country c
WHERE p.country_id = c.country_id
  AND (LOWER(p.product_name) LIKE '%папка%' OR LOWER(p.product_name) LIKE '%бумага%')
  AND c.country_name IN ('Польша', 'Литва', 'Германия');

-- 1в. Вычисляемое поле: стоимость позиции после скидки и налога.
SELECT si.sale_item_id, si.quantity, si.unit_price, si.discount_percent, si.tax_percent,
       ROUND(si.quantity * si.unit_price * (1 - si.discount_percent / 100.0)
       * (1 + si.tax_percent / 100.0), 2) AS item_total
FROM sale_item si
ORDER BY si.sale_item_id;

-- 1г. Несколько таблиц без явного JOIN: продажи, товары, поставщики и страны.
SELECT s.sale_date, p.product_name, sup.supplier_name, c.country_name,
       si.quantity, si.unit_price
FROM sale s, sale_item si, supplier_product sp, supplier sup, product p, country c
WHERE s.sale_id = si.sale_id
  AND si.supplier_product_id = sp.supplier_product_id
  AND sp.supplier_id = sup.supplier_id
  AND sp.product_id = p.product_id
  AND p.country_id = c.country_id
ORDER BY s.sale_date, p.product_name;

-- 1д. Агрегирующие функции: сводные показатели по позициям продаж.
SELECT COUNT(*) AS positions_count, SUM(quantity) AS total_quantity,
       AVG(unit_price) AS average_unit_price, MIN(unit_price) AS minimum_unit_price,
       MAX(unit_price) AS maximum_unit_price
FROM sale_item;

-- 1е. GROUP BY: количество и сумма продаж по каждому товару.
SELECT p.product_id, p.product_name, SUM(si.quantity) AS sold_quantity,
       SUM(si.quantity * si.unit_price) AS gross_sales
FROM product p
JOIN supplier_product sp ON sp.product_id = p.product_id
JOIN sale_item si ON si.supplier_product_id = sp.supplier_product_id
GROUP BY p.product_id, p.product_name;

-- 1ж. ORDER BY: продажи от поздней даты к ранней и по количеству.
SELECT s.sale_date, si.sale_item_id, si.quantity, si.unit_price
FROM sale s
JOIN sale_item si ON si.sale_id = s.sale_id
ORDER BY s.sale_date DESC, si.quantity DESC;

-- 1з.1 Скалярный подзапрос: позиции с ценой выше средней.
SELECT sale_item_id, quantity, unit_price
FROM sale_item
WHERE unit_price > (SELECT AVG(unit_price) FROM sale_item);

-- 1з.2 Подзапрос с IN: товары, присутствующие хотя бы в одной продаже.
SELECT product_id, product_name
FROM product
WHERE product_id IN (
    SELECT sp.product_id FROM supplier_product sp
    WHERE sp.supplier_product_id IN (SELECT si.supplier_product_id FROM sale_item si)
);

-- 1з.3 Коррелированный EXISTS: поставщики, товары которых продавались.
SELECT sup.supplier_id, sup.supplier_name
FROM supplier sup
WHERE EXISTS (
    SELECT 1 FROM supplier_product sp
    JOIN sale_item si ON si.supplier_product_id = sp.supplier_product_id
    WHERE sp.supplier_id = sup.supplier_id
);

-- 1и. UNION: единый список стран изготовления и поставщиков.
SELECT country_name AS name, 'Страна изготовления' AS entity_type FROM country
UNION
SELECT supplier_name AS name, 'Поставщик' AS entity_type FROM supplier
ORDER BY entity_type, name;

-- 1к. INTERSECT: товары, связанные с поставщиком и участвовавшие в продаже.
SELECT product_id FROM supplier_product
INTERSECT
SELECT sp.product_id FROM supplier_product sp
JOIN sale_item si ON si.supplier_product_id = sp.supplier_product_id;

-- 1л. EXCEPT: товары каталога, не попавшие ни в одну продажу.
SELECT product_id FROM product
EXCEPT
SELECT sp.product_id FROM supplier_product sp
JOIN sale_item si ON si.supplier_product_id = sp.supplier_product_id;

-- 1м. CASE: классификация позиций по объёму.
SELECT sale_item_id, quantity,
       CASE WHEN quantity >= 20 THEN 'Крупная поставка'
            WHEN quantity >= 10 THEN 'Средняя поставка'
            ELSE 'Малая поставка' END AS supply_size
FROM sale_item
ORDER BY sale_item_id;

-- 1н.1 INNER JOIN: товары и страны изготовления.
SELECT p.product_name, c.country_name
FROM product p INNER JOIN country c ON c.country_id = p.country_id;

-- 1н.2 LEFT JOIN: все товары, включая товары без поставщиков.
SELECT p.product_name, sp.supplier_product_id
FROM product p LEFT JOIN supplier_product sp ON sp.product_id = p.product_id;

-- 1н.3 RIGHT JOIN: все страны, включая страны без товаров.
SELECT p.product_name, c.country_name
FROM product p RIGHT JOIN country c ON c.country_id = p.country_id;

-- 1н.4 FULL OUTER JOIN: полный список товаров и стран.
SELECT p.product_name, c.country_name
FROM product p FULL OUTER JOIN country c ON c.country_id = p.country_id;

-- 1н.5 CROSS JOIN: все сочетания поставщиков и стран.
SELECT sup.supplier_name, c.country_name
FROM supplier sup CROSS JOIN country c;

-- 1о. Иерархический запрос: страна -> товар -> поставщик товара.
-- Используются существующие таблицы и связи, новые объекты не создаются.
WITH RECURSIVE hierarchy_nodes AS (
    SELECT 'C:' || c.country_id::text AS node_id, NULL::text AS parent_id,
           c.country_name AS node_name, 'Страна'::text AS node_type
    FROM country c
    UNION ALL
    SELECT 'P:' || p.product_id::text, 'C:' || c.country_id::text,
           p.product_name, 'Товар'::text
    FROM product p JOIN country c ON c.country_id = p.country_id
    UNION ALL
    SELECT 'S:' || sup.supplier_id::text || ':P:' || p.product_id::text,
           'P:' || p.product_id::text, sup.supplier_name, 'Поставщик'::text
    FROM supplier sup
    JOIN supplier_product sp ON sp.supplier_id = sup.supplier_id
    JOIN product p ON p.product_id = sp.product_id
), supply_tree AS (
    SELECT node_id, parent_id, node_name, node_type, 1 AS depth, node_id AS traversal_path
    FROM hierarchy_nodes WHERE parent_id IS NULL
    UNION ALL
    SELECT child.node_id, child.parent_id, child.node_name, child.node_type,
           parent.depth + 1, parent.traversal_path || ' > ' || child.node_id
    FROM hierarchy_nodes child JOIN supply_tree parent ON child.parent_id = parent.node_id
)
SELECT node_id, parent_id, node_name, node_type, depth, traversal_path
FROM supply_tree ORDER BY traversal_path;

-- 2. Индивидуальное задание варианта №5: пять представлений (VIEW).

-- 2.1 Общая стоимость поставленного товара с транспортом, скидкой и налогом.
CREATE OR REPLACE VIEW v4_01_total_supply_cost AS
SELECT si.sale_item_id, s.sale_date, p.product_name, sup.supplier_name,
       c.country_name, si.quantity, si.unit_price, si.discount_percent, si.tax_percent,
       COALESCE(te.transport_total, 0) AS transport_expenses,
       ROUND(si.quantity * si.unit_price * (1 - si.discount_percent / 100.0)
       * (1 + si.tax_percent / 100.0) + COALESCE(te.transport_total, 0), 2)
       AS total_cost_with_transport
FROM sale_item si
JOIN sale s ON s.sale_id = si.sale_id
JOIN supplier_product sp ON sp.supplier_product_id = si.supplier_product_id
JOIN supplier sup ON sup.supplier_id = sp.supplier_id
JOIN product p ON p.product_id = sp.product_id
JOIN country c ON c.country_id = p.country_id
LEFT JOIN (
    SELECT sale_item_id, SUM(expense_amount) AS transport_total
    FROM transport_expense GROUP BY sale_item_id
) te ON te.sale_item_id = si.sale_item_id;

-- 2.2 Сумма налога за каждый месяц (после применения скидки).
CREATE OR REPLACE VIEW v4_02_monthly_tax AS
SELECT DATE_TRUNC('month', s.sale_date)::date AS sale_month,
       ROUND(SUM(si.quantity * si.unit_price
       * (1 - si.discount_percent / 100.0) * si.tax_percent / 100.0), 2) AS total_tax
FROM sale s JOIN sale_item si ON si.sale_id = s.sale_id
GROUP BY DATE_TRUNC('month', s.sale_date)::date;

-- 2.3 Страна изготовления наиболее популярного товара.
-- Популярность измеряется суммой проданных единиц; равные лидеры сохраняются.
CREATE OR REPLACE VIEW v4_03_country_of_most_popular_product AS
WITH product_demand AS (
    SELECT p.product_id, p.product_name, c.country_id, c.country_name,
           SUM(si.quantity) AS sold_quantity,
           RANK() OVER (ORDER BY SUM(si.quantity) DESC) AS demand_rank
    FROM product p
    JOIN country c ON c.country_id = p.country_id
    JOIN supplier_product sp ON sp.product_id = p.product_id
    JOIN sale_item si ON si.supplier_product_id = sp.supplier_product_id
    GROUP BY p.product_id, p.product_name, c.country_id, c.country_name
)
SELECT product_id, product_name, country_id, country_name, sold_quantity
FROM product_demand WHERE demand_rank = 1;

-- 2.4 Самый дешёвый товар, поступающий без лицензии (по цене единицы).
-- При одинаковой минимальной цене выводятся все соответствующие товары.
CREATE OR REPLACE VIEW v4_04_cheapest_unlicensed_product AS
SELECT p.product_id, p.product_name, sup.supplier_name, c.country_name, si.unit_price
FROM sale_item si
JOIN supplier_product sp ON sp.supplier_product_id = si.supplier_product_id
JOIN product p ON p.product_id = sp.product_id
JOIN supplier sup ON sup.supplier_id = sp.supplier_id
JOIN country c ON c.country_id = p.country_id
WHERE sp.license_available = FALSE
  AND si.unit_price = (
      SELECT MIN(si2.unit_price)
      FROM sale_item si2
      JOIN supplier_product sp2 ON sp2.supplier_product_id = si2.supplier_product_id
      WHERE sp2.license_available = FALSE
  );

-- 2.5 Страна с максимальными суммарными транспортными расходами.
-- При равенстве максимальных значений выводятся все страны-лидеры.
CREATE OR REPLACE VIEW v4_05_country_max_transport_expenses AS
WITH country_transport AS (
    SELECT c.country_id, c.country_name, SUM(te.expense_amount) AS total_transport_expenses,
           RANK() OVER (ORDER BY SUM(te.expense_amount) DESC) AS expense_rank
    FROM country c
    JOIN product p ON p.country_id = c.country_id
    JOIN supplier_product sp ON sp.product_id = p.product_id
    JOIN sale_item si ON si.supplier_product_id = sp.supplier_product_id
    JOIN transport_expense te ON te.sale_item_id = si.sale_item_id
    GROUP BY c.country_id, c.country_name
)
SELECT country_id, country_name, total_transport_expenses
FROM country_transport WHERE expense_rank = 1;

-- Контрольный просмотр результатов пяти индивидуальных представлений.
SELECT * FROM v4_01_total_supply_cost ORDER BY sale_date, sale_item_id;
SELECT * FROM v4_02_monthly_tax ORDER BY sale_month;
SELECT * FROM v4_03_country_of_most_popular_product;
SELECT * FROM v4_04_cheapest_unlicensed_product;
SELECT * FROM v4_05_country_max_transport_expenses;
