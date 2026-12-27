-- Лабораторная работа №2. Вариант 5: Работа фирмы с поставщиками
-- База данных: копия lab1_variant5.sqlite (SQLite).
PRAGMA foreign_keys = ON;

-- 1. Проверка ограничений, уже созданных в таблицах ЛР1.
SELECT name, sql
FROM sqlite_master
WHERE type = 'table' AND name NOT LIKE 'sqlite_%'
ORDER BY name;

PRAGMA table_info(country);
PRAGMA foreign_key_list(product);
PRAGMA foreign_key_list(supplier_product);
PRAGMA foreign_key_list(sale_item);
PRAGMA foreign_key_list(transport_expense);
PRAGMA index_list(country);
PRAGMA index_list(supplier_product);

-- 2. Создание новой таблицы (не менее трех полей).
CREATE TABLE lab2_temp (
    temp_id INTEGER PRIMARY KEY,
    temp_name TEXT NOT NULL,
    temp_quantity INTEGER NOT NULL CHECK (temp_quantity > 0)
);

-- 3. Добавление нового столбца.
ALTER TABLE lab2_temp
ADD COLUMN temp_note TEXT NOT NULL DEFAULT 'Нет примечания';

-- 4. Удаление второго столбца новой таблицы.
ALTER TABLE lab2_temp
DROP COLUMN temp_name;

-- 5. Удаление всей новой таблицы.
DROP TABLE lab2_temp;

-- 6. Контроль результата.
SELECT name
FROM sqlite_master
WHERE type = 'table' AND name = 'lab2_temp';

PRAGMA foreign_key_check;
