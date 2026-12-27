-- Лабораторная работа №5. Вариант 5: «Работа фирмы с поставщиками»
-- Тема: SQL. Индексы и представления.
-- Выполнил: Жуков Григорий, группа ПРИ-О-25/1
-- СУБД: PostgreSQL
-- Предусловие: база и семь таблиц предметной области созданы и заполнены по ЛР1–ЛР3.
-- Скрипт рассчитан на однократный запуск в схеме public.

BEGIN;

-- =====================================================================
-- 1. Представления четырех требуемых видов
-- =====================================================================

-- 1.1. Простое нематериализованное представление.
CREATE VIEW v5_01_simple_products AS
SELECT product_id, product_name, country_id
FROM product;

-- 1.2. Материализованное неизменяемое представление.
-- Содержит агрегированные показатели продаж по каждому товару.
CREATE MATERIALIZED VIEW v5_02_materialized_product_sales AS
SELECT p.product_id,
       p.product_name,
       COALESCE(SUM(si.quantity), 0)::BIGINT AS sold_quantity,
       COALESCE(ROUND(SUM(si.quantity * si.unit_price), 2), 0)::NUMERIC(12,2) AS gross_sales
FROM product AS p
LEFT JOIN supplier_product AS sp ON sp.product_id = p.product_id
LEFT JOIN sale_item AS si ON si.supplier_product_id = sp.supplier_product_id
GROUP BY p.product_id, p.product_name;

-- 1.3. Простое изменяемое представление с CHECK OPTION:
-- строки, которые перестают удовлетворять условию quantity >= 10,
-- нельзя изменить через это представление.
CREATE VIEW v5_03_checked_sale_items AS
SELECT sale_item_id, sale_id, supplier_product_id,
       quantity, unit_price, discount_percent, tax_percent
FROM sale_item
WHERE quantity >= 10
WITH LOCAL CHECK OPTION;

-- 1.4. Простое изменяемое представление без CHECK OPTION:
-- через него можно изменить строку так, что после изменения она
-- перестанет отображаться в представлении.
CREATE VIEW v5_04_unchecked_sale_items AS
SELECT sale_item_id, sale_id, supplier_product_id,
       quantity, unit_price, discount_percent, tax_percent
FROM sale_item
WHERE quantity >= 10;

-- Контроль исходного состава представлений.
SELECT * FROM v5_01_simple_products ORDER BY product_id;
SELECT * FROM v5_02_materialized_product_sales ORDER BY product_id;
SELECT * FROM v5_03_checked_sale_items ORDER BY sale_item_id;
SELECT * FROM v5_04_unchecked_sale_items ORDER BY sale_item_id;

-- =====================================================================
-- 2. Модификация базовых таблиц через изменяемые представления.
-- Все демонстрационные изменения выполняются в savepoint и затем
-- отменяются, чтобы сохранить исходное наполнение базы для следующих ЛР.
-- =====================================================================
SAVEPOINT view_modification_demo;

-- 2.1. UPDATE через представление с CHECK OPTION: допустимое изменение.
UPDATE v5_03_checked_sale_items
SET quantity = quantity + 1
WHERE sale_item_id = 1;

-- 2.2. Проверка ограничения пункта 1.3.
-- Попытка сделать строку невидимой через представление с CHECK OPTION
-- должна завершиться check_violation. Ошибка перехватывается, сценарий
-- продолжает выполнение.
DO $$
BEGIN
    BEGIN
        UPDATE v5_03_checked_sale_items
        SET quantity = 5
        WHERE sale_item_id = 1;
        RAISE EXCEPTION 'Ожидалось нарушение CHECK OPTION, но UPDATE выполнен';
    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'Проверка пройдена: CHECK OPTION запретил UPDATE строки за пределы представления';
    END;
END;
$$;

-- 2.3. UPDATE через простое представление без CHECK OPTION.
-- Строка обновляется в базовой таблице, после чего исчезает из представления.
UPDATE v5_04_unchecked_sale_items
SET quantity = 5
WHERE sale_item_id = 1;

-- 2.4. INSERT через простое представление без CHECK OPTION.
-- Вставленная строка не удовлетворяет условию представления и не отображается в нем.
INSERT INTO v5_04_unchecked_sale_items
    (sale_item_id, sale_id, supplier_product_id, quantity,
     unit_price, discount_percent, tax_percent)
VALUES
    (1000, 1, 2, 5, 4.50, 0, 21);

-- 2.5. DELETE через изменяемое представление.
DELETE FROM v5_03_checked_sale_items
WHERE sale_item_id = 4;

-- Проверка результатов изменения через представления и базовую таблицу.
SELECT sale_item_id, quantity
FROM v5_03_checked_sale_items
ORDER BY sale_item_id;
SELECT sale_item_id, quantity
FROM v5_04_unchecked_sale_items
ORDER BY sale_item_id;
SELECT sale_item_id, quantity
FROM sale_item
WHERE sale_item_id IN (1, 15, 1000)
ORDER BY sale_item_id;

-- =====================================================================
-- 3. Обновление материализованного представления.
-- =====================================================================
REFRESH MATERIALIZED VIEW v5_02_materialized_product_sales;
SELECT * FROM v5_02_materialized_product_sales ORDER BY product_id;

-- Отменяем только демонстрационные изменения данных. Все команды DDL
-- ниже выполняются уже после отката и сохраняются при COMMIT.
ROLLBACK TO SAVEPOINT view_modification_demo;
REFRESH MATERIALIZED VIEW v5_02_materialized_product_sales;

-- =====================================================================
-- 4. Индексы четырех требуемых видов.
-- =====================================================================

-- 4.1. Простой индекс для целой таблицы.
CREATE INDEX idx_v5_sale_date
    ON sale (sale_date);

-- 4.2. Составной частичный индекс таблицы sale_item.
CREATE INDEX idx_v5_sale_item_discount_quantity
    ON sale_item (discount_percent, quantity)
    WHERE discount_percent > 0;

-- 4.3. Уникальный индекс к материализованному представлению.
CREATE UNIQUE INDEX idx_v5_materialized_product_id
    ON v5_02_materialized_product_sales (product_id);

-- 4.4. Составной индекс с заданной сортировкой.
CREATE INDEX idx_v5_supplier_product_order
    ON supplier_product (supplier_id ASC, product_id DESC);

-- Контроль созданных индексов.
SELECT indexname, tablename, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND indexname IN (
      'idx_v5_sale_date',
      'idx_v5_sale_item_discount_quantity',
      'idx_v5_materialized_product_id',
      'idx_v5_supplier_product_order'
  )
ORDER BY indexname;

-- =====================================================================
-- 5. Переименование одного представления.
-- =====================================================================
ALTER VIEW v5_01_simple_products
RENAME TO v5_01_products_simple_renamed;

-- Проверка переименованного представления.
SELECT * FROM v5_01_products_simple_renamed ORDER BY product_id;

-- =====================================================================
-- 6. Удаление одного индекса и одного представления.
-- =====================================================================
DROP INDEX idx_v5_sale_date;
DROP VIEW v5_03_checked_sale_items;

-- =====================================================================
-- Возврат демонстрационных данных в исходное состояние.
-- Объекты схемы (представления, материализованное представление, индексы)
-- сохраняются; DML из раздела 2 отменяется.
-- =====================================================================
-- Итоговые проверки сохранности исходных данных и состояния объектов.
SELECT COUNT(*) AS sale_item_rows FROM sale_item;
SELECT * FROM v5_02_materialized_product_sales ORDER BY product_id;
SELECT indexname, tablename, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND indexname IN (
      'idx_v5_sale_item_discount_quantity',
      'idx_v5_materialized_product_id',
      'idx_v5_supplier_product_order',
      'idx_v5_sale_date'
  )
ORDER BY indexname;

COMMIT;
