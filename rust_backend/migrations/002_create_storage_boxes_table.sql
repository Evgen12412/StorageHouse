-- Миграция для создания таблицы коробок хранения
-- Создается: 2024-09-12
-- Описание: Таблица для хранения информации о коробках внутри хранилищ

CREATE TABLE IF NOT EXISTS storage_boxes (
    -- Уникальный идентификатор коробки
    id TEXT PRIMARY KEY NOT NULL,
    
    -- Идентификатор хранилища, к которому принадлежит коробка
    storage_id TEXT NOT NULL,
    
    -- Название коробки (например, "Инструменты", "Одежда")
    name TEXT NOT NULL CHECK(length(name) >= 1 AND length(name) <= 100),
    
    -- Описание содержимого коробки (необязательное поле)
    description TEXT CHECK(length(description) <= 500),
    
    -- Путь к изображению коробки (необязательное поле)
    image_path TEXT,
    
    -- Статус заполненности коробки
    -- 'Empty' - пустая, 'PartiallyFilled' - частично заполнена, 'Full' - полная
    status TEXT NOT NULL DEFAULT 'Empty' 
        CHECK(status IN ('Empty', 'PartiallyFilled', 'Full')),
    
    -- Дата создания коробки
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Дата последнего обновления
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Количество предметов в коробке (денормализованное поле)
    items_count INTEGER NOT NULL DEFAULT 0 CHECK(items_count >= 0),
    
    -- Максимальная вместимость коробки (опциональное ограничение)
    max_capacity INTEGER CHECK(max_capacity > 0),
    
    -- Внешний ключ на таблицу хранилищ
    FOREIGN KEY (storage_id) REFERENCES storages(id) ON DELETE CASCADE
);

-- Индексы для оптимизации запросов
CREATE INDEX IF NOT EXISTS idx_storage_boxes_storage_id ON storage_boxes(storage_id);
CREATE INDEX IF NOT EXISTS idx_storage_boxes_name ON storage_boxes(name);
CREATE INDEX IF NOT EXISTS idx_storage_boxes_status ON storage_boxes(status);
CREATE INDEX IF NOT EXISTS idx_storage_boxes_created_at ON storage_boxes(created_at);
CREATE INDEX IF NOT EXISTS idx_storage_boxes_updated_at ON storage_boxes(updated_at);

-- Составной индекс для быстрого поиска коробок по хранилищу и статусу
CREATE INDEX IF NOT EXISTS idx_storage_boxes_storage_status ON storage_boxes(storage_id, status);

-- Триггер для автоматического обновления поля updated_at при изменении записи
CREATE TRIGGER IF NOT EXISTS update_storage_box_updated_at
    AFTER UPDATE ON storage_boxes
    FOR EACH ROW
BEGIN
    UPDATE storage_boxes SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;