/// Доменная сущность "Коробка хранения"
/// Представляет коробку внутри хранилища, которая содержит предметы
/// Имеет статус заполненности и может содержать изображение

use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use uuid::Uuid;
use validator::Validate;

/// Статус заполненности коробки
#[derive(Debug, Clone, Serialize, Deserialize, PartialEq)]
pub enum BoxStatus {
    /// Коробка пустая
    Empty,
    /// Коробка частично заполнена
    PartiallyFilled,
    /// Коробка полностью заполнена
    Full,
}

impl Default for BoxStatus {
    fn default() -> Self {
        BoxStatus::Empty
    }
}

/// Доменная сущность коробки хранения
#[derive(Debug, Clone, Serialize, Deserialize, Validate)]
pub struct StorageBox {
    /// Уникальный идентификатор коробки
    pub id: Uuid,
    
    /// Идентификатор хранилища, к которому принадлежит коробка
    pub storage_id: Uuid,
    
    /// Название коробки (например, "Инструменты", "Одежда")
    #[validate(length(min = 1, max = 100, message = "Название коробки должно быть от 1 до 100 символов"))]
    pub name: String,
    
    /// Описание содержимого коробки (необязательное поле)
    #[validate(length(max = 500, message = "Описание не должно превышать 500 символов"))]
    pub description: Option<String>,
    
    /// Путь к изображению коробки (необязательное поле)
    pub image_path: Option<String>,
    
    /// Статус заполненности коробки
    pub status: BoxStatus,
    
    /// Дата создания коробки
    pub created_at: DateTime<Utc>,
    
    /// Дата последнего обновления
    pub updated_at: DateTime<Utc>,
    
    /// Количество предметов в коробке (вычисляемое поле)
    pub items_count: u32,
    
    /// Максимальная вместимость коробки (опциональное ограничение)
    pub max_capacity: Option<u32>,
}

impl StorageBox {
    /// Создает новую коробку хранения
    /// 
    /// # Аргументы
    /// * `storage_id` - Идентификатор родительского хранилища
    /// * `name` - Название коробки
    /// * `description` - Описание коробки (опционально)
    /// * `image_path` - Путь к изображению (опционально)
    /// * `max_capacity` - Максимальная вместимость (опционально)
    /// 
    /// # Возвращает
    /// * `Result<StorageBox, validator::ValidationErrors>` - Новая коробка или ошибки валидации
    pub fn new(
        storage_id: Uuid,
        name: String,
        description: Option<String>,
        image_path: Option<String>,
        max_capacity: Option<u32>,
    ) -> Result<Self, validator::ValidationErrors> {
        let storage_box = Self {
            id: Uuid::new_v4(),
            storage_id,
            name,
            description,
            image_path,
            status: BoxStatus::Empty,
            created_at: Utc::now(),
            updated_at: Utc::now(),
            items_count: 0,
            max_capacity,
        };
        
        // Валидация полей
        storage_box.validate()?;
        Ok(storage_box)
    }
    
    /// Обновляет название коробки
    /// 
    /// # Аргументы
    /// * `name` - Новое название
    /// 
    /// # Возвращает
    /// * `Result<(), validator::ValidationErrors>` - Успех или ошибки валидации
    pub fn update_name(&mut self, name: String) -> Result<(), validator::ValidationErrors> {
        // Создаем временную копию для валидации
        let temp_box = Self {
            name: name.clone(),
            ..self.clone()
        };
        
        temp_box.validate()?;
        
        // Если валидация прошла успешно, обновляем поля
        self.name = name;
        self.updated_at = Utc::now();
        
        Ok(())
    }
    
    /// Обновляет описание коробки
    /// 
    /// # Аргументы
    /// * `description` - Новое описание
    /// 
    /// # Возвращает
    /// * `Result<(), validator::ValidationErrors>` - Успех или ошибки валидации
    pub fn update_description(&mut self, description: Option<String>) -> Result<(), validator::ValidationErrors> {
        // Создаем временную копию для валидации
        let temp_box = Self {
            description: description.clone(),
            ..self.clone()
        };
        
        temp_box.validate()?;
        
        // Если валидация прошла успешно, обновляем поля
        self.description = description;
        self.updated_at = Utc::now();
        
        Ok(())
    }
    
    /// Обновляет изображение коробки
    /// 
    /// # Аргументы
    /// * `image_path` - Новый путь к изображению
    pub fn update_image(&mut self, image_path: Option<String>) {
        self.image_path = image_path;
        self.updated_at = Utc::now();
    }
    
    /// Обновляет количество предметов и автоматически пересчитывает статус
    /// 
    /// # Аргументы
    /// * `items_count` - Новое количество предметов
    pub fn update_items_count(&mut self, items_count: u32) {
        self.items_count = items_count;
        self.status = self.calculate_status();
        self.updated_at = Utc::now();
    }
    
    /// Устанавливает максимальную вместимость коробки
    /// 
    /// # Аргументы
    /// * `max_capacity` - Максимальная вместимость
    pub fn set_max_capacity(&mut self, max_capacity: Option<u32>) {
        self.max_capacity = max_capacity;
        self.status = self.calculate_status(); // Пересчитываем статус
        self.updated_at = Utc::now();
    }
    
    /// Вычисляет статус коробки на основе количества предметов и максимальной вместимости
    fn calculate_status(&self) -> BoxStatus {
        match self.items_count {
            0 => BoxStatus::Empty,
            count => {
                if let Some(max_cap) = self.max_capacity {
                    if count >= max_cap {
                        BoxStatus::Full
                    } else {
                        BoxStatus::PartiallyFilled
                    }
                } else {
                    // Если максимальная вместимость не задана, используем эвристику
                    // Считаем коробку полной, если в ней больше 20 предметов
                    if count >= 20 {
                        BoxStatus::Full
                    } else {
                        BoxStatus::PartiallyFilled
                    }
                }
            }
        }
    }
    
    /// Проверяет, пустая ли коробка
    pub fn is_empty(&self) -> bool {
        self.items_count == 0
    }
    
    /// Проверяет, полная ли коробка
    pub fn is_full(&self) -> bool {
        matches!(self.status, BoxStatus::Full)
    }
    
    /// Проверяет, может ли коробка вместить еще предметы
    pub fn can_add_items(&self, additional_count: u32) -> bool {
        if let Some(max_cap) = self.max_capacity {
            self.items_count + additional_count <= max_cap
        } else {
            // Если лимит не задан, считаем что можно добавить
            true
        }
    }
    
    /// Возвращает процент заполненности коробки
    pub fn fill_percentage(&self) -> f32 {
        if let Some(max_cap) = self.max_capacity {
            if max_cap > 0 {
                (self.items_count as f32 / max_cap as f32 * 100.0).min(100.0)
            } else {
                0.0
            }
        } else {
            // Если лимит не задан, используем эвристику (20 предметов = 100%)
            (self.items_count as f32 / 20.0 * 100.0).min(100.0)
        }
    }
    
    /// Возвращает возраст коробки в днях
    pub fn age_in_days(&self) -> i64 {
        (Utc::now() - self.created_at).num_days()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_create_new_storage_box() {
        let storage_id = Uuid::new_v4();
        let storage_box = StorageBox::new(
            storage_id,
            "Тестовая коробка".to_string(),
            Some("Описание тестовой коробки".to_string()),
            None,
            Some(10),
        );
        
        assert!(storage_box.is_ok());
        let storage_box = storage_box.unwrap();
        assert_eq!(storage_box.storage_id, storage_id);
        assert_eq!(storage_box.name, "Тестовая коробка");
        assert!(storage_box.description.is_some());
        assert_eq!(storage_box.status, BoxStatus::Empty);
        assert_eq!(storage_box.items_count, 0);
        assert_eq!(storage_box.max_capacity, Some(10));
    }

    #[test]
    fn test_box_validation() {
        let storage_id = Uuid::new_v4();
        
        // Тест с пустым названием
        let result = StorageBox::new(storage_id, "".to_string(), None, None, None);
        assert!(result.is_err());
        
        // Тест с очень длинным названием
        let long_name = "a".repeat(101);
        let result = StorageBox::new(storage_id, long_name, None, None, None);
        assert!(result.is_err());
    }

    #[test]
    fn test_update_items_count_and_status() {
        let storage_id = Uuid::new_v4();
        let mut storage_box = StorageBox::new(
            storage_id,
            "Тестовая коробка".to_string(),
            None,
            None,
            Some(10),
        ).unwrap();
        
        // Проверяем начальное состояние
        assert_eq!(storage_box.status, BoxStatus::Empty);
        assert!(storage_box.is_empty());
        
        // Добавляем несколько предметов
        storage_box.update_items_count(5);
        assert_eq!(storage_box.status, BoxStatus::PartiallyFilled);
        assert!(!storage_box.is_empty());
        assert!(!storage_box.is_full());
        
        // Заполняем коробку полностью
        storage_box.update_items_count(10);
        assert_eq!(storage_box.status, BoxStatus::Full);
        assert!(storage_box.is_full());
    }

    #[test]
    fn test_can_add_items() {
        let storage_id = Uuid::new_v4();
        let mut storage_box = StorageBox::new(
            storage_id,
            "Тестовая коробка".to_string(),
            None,
            None,
            Some(10),
        ).unwrap();
        
        storage_box.update_items_count(5);
        
        // Можем добавить еще 5 предметов
        assert!(storage_box.can_add_items(5));
        
        // Не можем добавить 6 предметов
        assert!(!storage_box.can_add_items(6));
    }

    #[test]
    fn test_fill_percentage() {
        let storage_id = Uuid::new_v4();
        let mut storage_box = StorageBox::new(
            storage_id,
            "Тестовая коробка".to_string(),
            None,
            None,
            Some(10),
        ).unwrap();
        
        storage_box.update_items_count(5);
        assert_eq!(storage_box.fill_percentage(), 50.0);
        
        storage_box.update_items_count(10);
        assert_eq!(storage_box.fill_percentage(), 100.0);
    }

    #[test]
    fn test_box_without_max_capacity() {
        let storage_id = Uuid::new_v4();
        let mut storage_box = StorageBox::new(
            storage_id,
            "Тестовая коробка".to_string(),
            None,
            None,
            None, // Без максимальной вместимости
        ).unwrap();
        
        // Добавляем 15 предметов (меньше эвристического лимита в 20)
        storage_box.update_items_count(15);
        assert_eq!(storage_box.status, BoxStatus::PartiallyFilled);
        
        // Добавляем 20 предметов (достигаем эвристического лимита)
        storage_box.update_items_count(20);
        assert_eq!(storage_box.status, BoxStatus::Full);
    }
}