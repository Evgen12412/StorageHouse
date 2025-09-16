-- Миграция для создания таблицы тегов
-- Создается: 2024-09-12
-- Описание: Таблица для хранения тегов, используемых для категоризации предметов

CREATE TABLE IF NOT EXISTS tags (
    -- Уникальный идентификатор тега
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    
    -- Название тега (уникальное)
    name TEXT NOT NULL UNIQUE CHECK(length(name) >= 1 AND length(name) <= 50),
    
    -- Описание тега (опционально)
    description TEXT CHECK(length(description) <= 200),
    
    -- Цвет тега в HEX формате (опционально, для UI)
    color TEXT CHECK(color IS NULL OR (length(color) = 7 AND color LIKE '#%')),
    
    -- Дата создания тега
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Количество использований тега (денормализованное поле)
    usage_count INTEGER NOT NULL DEFAULT 0 CHECK(usage_count >= 0)
);

-- Индексы для оптимизации запросов
CREATE INDEX IF NOT EXISTS idx_tags_name ON tags(name);
CREATE INDEX IF NOT EXISTS idx_tags_usage_count ON tags(usage_count DESC);
CREATE INDEX IF NOT EXISTS idx_tags_created_at ON tags(created_at);


-- Миграция для создания таблицы связи предметов и тегов
-- Связь многие-ко-многим между предметами и тегами

CREATE TABLE IF NOT EXISTS item_tags (
    -- Составной первичный ключ
    item_id TEXT NOT NULL,
    tag_id INTEGER NOT NULL,
    
    -- Дата создания связи
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    PRIMARY KEY (item_id, tag_id),
    
    -- Внешние ключи
    FOREIGN KEY (item_id) REFERENCES items(id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
);

-- Индексы для оптимизации запросов
CREATE INDEX IF NOT EXISTS idx_item_tags_item_id ON item_tags(item_id);
CREATE INDEX IF NOT EXISTS idx_item_tags_tag_id ON item_tags(tag_id);
CREATE INDEX IF NOT EXISTS idx_item_tags_created_at ON item_tags(created_at);