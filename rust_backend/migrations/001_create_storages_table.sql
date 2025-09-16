-- Миграция для создания таблицы хранилищ
-- Создается: 2024-09-12
-- Описание: Основная таблица для хранения информации о хранилищах (гараж, квартира, дача и т.д.)

CREATE TABLE IF NOT EXISTS storages (
    -- Уникальный идентификатор хранилища
    id TEXT PRIMARY KEY NOT NULL,
    
    -- Название хранилища (например, "Гараж", "Квартира")
    name TEXT NOT NULL CHECK(length(name) >= 1 AND length(name) <= 100),
    
    -- Описание хранилища (необязательное поле)
    description TEXT CHECK(length(description) <= 500),
    
    -- Дата создания хранилища
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Дата последнего обновления
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Количество коробок в хранилище (денормализованное поле для быстрого доступа)
    boxes_count INTEGER NOT NULL DEFAULT 0 CHECK(boxes_count >= 0),
    
    -- Общее количество предметов во всех коробках (денормализованное поле)
    total_items_count INTEGER NOT NULL DEFAULT 0 CHECK(total_items_count >= 0),
    
    -- Процент заполненности хранилища (0-100)
    fill_percentage REAL NOT NULL DEFAULT 0.0 CHECK(fill_percentage >= 0.0 AND fill_percentage <= 100.0)
);

-- Индексы для оптимизации запросов
CREATE INDEX IF NOT EXISTS idx_storages_name ON storages(name);
CREATE INDEX IF NOT EXISTS idx_storages_created_at ON storages(created_at);
CREATE INDEX IF NOT EXISTS idx_storages_updated_at ON storages(updated_at);

-- Триггер для автоматического обновления поля updated_at при изменении записи
CREATE TRIGGER IF NOT EXISTS update_storage_updated_at
    AFTER UPDATE ON storages
    FOR EACH ROW
BEGIN
    UPDATE storages SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;