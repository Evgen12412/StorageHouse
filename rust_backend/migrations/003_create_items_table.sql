-- Миграция для создания таблицы предметов
-- Создается: 2024-09-12
-- Описание: Таблица для хранения информации о предметах в коробках

CREATE TABLE IF NOT EXISTS items (
    -- Уникальный идентификатор предмета
    id TEXT PRIMARY KEY NOT NULL,
    
    -- Идентификатор коробки, в которой находится предмет
    box_id TEXT NOT NULL,
    
    -- Название предмета (например, "Молоток", "Зимняя куртка")
    title TEXT NOT NULL CHECK(length(title) >= 1 AND length(title) <= 100),
    
    -- Подробное описание предмета (необязательное поле)
    description TEXT CHECK(length(description) <= 1000),
    
    -- Путь к изображению предмета (необязательное поле)
    image_path TEXT,
    
    -- Дата создания записи о предмете
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Дата последнего обновления
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Количество единиц данного предмета (по умолчанию 1)
    quantity INTEGER NOT NULL DEFAULT 1 CHECK(quantity > 0),
    
    -- Примерная стоимость предмета (опционально)
    estimated_value REAL CHECK(estimated_value >= 0.0),
    
    -- Дата покупки предмета (опционально)
    purchase_date DATETIME,
    
    -- Место покупки (опционально)
    purchase_location TEXT CHECK(length(purchase_location) <= 200),
    
    -- Состояние предмета (например, "новое", "хорошее", "изношенное")
    condition TEXT CHECK(length(condition) <= 50),
    
    -- Срок годности или важная дата (опционально)
    expiry_date DATETIME,
    
    -- Заметки пользователя о предмете
    notes TEXT CHECK(length(notes) <= 500),
    
    -- Внешний ключ на таблицу коробок
    FOREIGN KEY (box_id) REFERENCES storage_boxes(id) ON DELETE CASCADE
);

-- Индексы для оптимизации запросов
CREATE INDEX IF NOT EXISTS idx_items_box_id ON items(box_id);
CREATE INDEX IF NOT EXISTS idx_items_title ON items(title);
CREATE INDEX IF NOT EXISTS idx_items_created_at ON items(created_at);
CREATE INDEX IF NOT EXISTS idx_items_updated_at ON items(updated_at);
CREATE INDEX IF NOT EXISTS idx_items_purchase_date ON items(purchase_date);
CREATE INDEX IF NOT EXISTS idx_items_expiry_date ON items(expiry_date);
CREATE INDEX IF NOT EXISTS idx_items_estimated_value ON items(estimated_value);

-- Составной индекс для быстрого поиска предметов по коробке и названию
CREATE INDEX IF NOT EXISTS idx_items_box_title ON items(box_id, title);

-- Индекс для поиска по состоянию предметов
CREATE INDEX IF NOT EXISTS idx_items_condition ON items(condition);

-- Триггер для автоматического обновления поля updated_at при изменении записи
CREATE TRIGGER IF NOT EXISTS update_item_updated_at
    AFTER UPDATE ON items
    FOR EACH ROW
BEGIN
    UPDATE items SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;