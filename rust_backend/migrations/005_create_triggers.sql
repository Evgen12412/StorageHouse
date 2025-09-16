-- Миграция для создания триггеров автоматического обновления счетчиков
-- Создается: 2024-09-12
-- Описание: Триггеры для автоматического пересчета денормализованных полей

-- Триггеры для обновления количества коробок в хранилище
CREATE TRIGGER IF NOT EXISTS update_storage_boxes_count_insert
    AFTER INSERT ON storage_boxes
    FOR EACH ROW
BEGIN
    UPDATE storages 
    SET boxes_count = (
        SELECT COUNT(*) FROM storage_boxes WHERE storage_id = NEW.storage_id
    )
    WHERE id = NEW.storage_id;
END;

CREATE TRIGGER IF NOT EXISTS update_storage_boxes_count_delete
    AFTER DELETE ON storage_boxes
    FOR EACH ROW
BEGIN
    UPDATE storages 
    SET boxes_count = (
        SELECT COUNT(*) FROM storage_boxes WHERE storage_id = OLD.storage_id
    )
    WHERE id = OLD.storage_id;
END;

-- Триггеры для обновления количества предметов в коробке
CREATE TRIGGER IF NOT EXISTS update_box_items_count_insert
    AFTER INSERT ON items
    FOR EACH ROW
BEGIN
    UPDATE storage_boxes 
    SET items_count = (
        SELECT COALESCE(SUM(quantity), 0) FROM items WHERE box_id = NEW.box_id
    )
    WHERE id = NEW.box_id;
    
    -- Обновляем статус коробки на основе количества предметов
    UPDATE storage_boxes
    SET status = CASE
        WHEN items_count = 0 THEN 'Empty'
        WHEN max_capacity IS NOT NULL AND items_count >= max_capacity THEN 'Full'
        WHEN max_capacity IS NULL AND items_count >= 20 THEN 'Full'
        ELSE 'PartiallyFilled'
    END
    WHERE id = NEW.box_id;
END;

CREATE TRIGGER IF NOT EXISTS update_box_items_count_delete
    AFTER DELETE ON items
    FOR EACH ROW
BEGIN
    UPDATE storage_boxes 
    SET items_count = (
        SELECT COALESCE(SUM(quantity), 0) FROM items WHERE box_id = OLD.box_id
    )
    WHERE id = OLD.box_id;
    
    -- Обновляем статус коробки на основе количества предметов
    UPDATE storage_boxes
    SET status = CASE
        WHEN items_count = 0 THEN 'Empty'
        WHEN max_capacity IS NOT NULL AND items_count >= max_capacity THEN 'Full'
        WHEN max_capacity IS NULL AND items_count >= 20 THEN 'Full'
        ELSE 'PartiallyFilled'
    END
    WHERE id = OLD.box_id;
END;

CREATE TRIGGER IF NOT EXISTS update_box_items_count_update
    AFTER UPDATE ON items
    FOR EACH ROW
    WHEN OLD.quantity != NEW.quantity OR OLD.box_id != NEW.box_id
BEGIN
    -- Обновляем старую коробку (если предмет был перемещен)
    UPDATE storage_boxes 
    SET items_count = (
        SELECT COALESCE(SUM(quantity), 0) FROM items WHERE box_id = OLD.box_id
    )
    WHERE id = OLD.box_id;
    
    -- Обновляем новую коробку
    UPDATE storage_boxes 
    SET items_count = (
        SELECT COALESCE(SUM(quantity), 0) FROM items WHERE box_id = NEW.box_id
    )
    WHERE id = NEW.box_id;
    
    -- Обновляем статус старой коробки
    UPDATE storage_boxes
    SET status = CASE
        WHEN items_count = 0 THEN 'Empty'
        WHEN max_capacity IS NOT NULL AND items_count >= max_capacity THEN 'Full'
        WHEN max_capacity IS NULL AND items_count >= 20 THEN 'Full'
        ELSE 'PartiallyFilled'
    END
    WHERE id = OLD.box_id;
    
    -- Обновляем статус новой коробки
    UPDATE storage_boxes
    SET status = CASE
        WHEN items_count = 0 THEN 'Empty'
        WHEN max_capacity IS NOT NULL AND items_count >= max_capacity THEN 'Full'
        WHEN max_capacity IS NULL AND items_count >= 20 THEN 'Full'
        ELSE 'PartiallyFilled'
    END
    WHERE id = NEW.box_id;
END;

-- Триггеры для обновления общего количества предметов в хранилище
CREATE TRIGGER IF NOT EXISTS update_storage_total_items_insert
    AFTER UPDATE ON storage_boxes
    FOR EACH ROW
    WHEN OLD.items_count != NEW.items_count
BEGIN
    UPDATE storages 
    SET total_items_count = (
        SELECT COALESCE(SUM(items_count), 0) 
        FROM storage_boxes 
        WHERE storage_id = NEW.storage_id
    )
    WHERE id = NEW.storage_id;
END;

-- Триггер для обновления счетчика использования тегов
CREATE TRIGGER IF NOT EXISTS update_tag_usage_count_insert
    AFTER INSERT ON item_tags
    FOR EACH ROW
BEGIN
    UPDATE tags 
    SET usage_count = usage_count + 1
    WHERE id = NEW.tag_id;
END;

CREATE TRIGGER IF NOT EXISTS update_tag_usage_count_delete
    AFTER DELETE ON item_tags
    FOR EACH ROW
BEGIN
    UPDATE tags 
    SET usage_count = usage_count - 1
    WHERE id = OLD.tag_id;
END;

-- Триггер для автоматического обновления процента заполненности хранилища
-- Простая эвристика: считаем, что хранилище заполнено на 100% при 100 предметах
CREATE TRIGGER IF NOT EXISTS update_storage_fill_percentage
    AFTER UPDATE ON storages
    FOR EACH ROW
    WHEN OLD.total_items_count != NEW.total_items_count
BEGIN
    UPDATE storages
    SET fill_percentage = CASE
        WHEN NEW.total_items_count >= 100 THEN 100.0
        ELSE (NEW.total_items_count * 1.0 / 100.0) * 100.0
    END
    WHERE id = NEW.id;
END;