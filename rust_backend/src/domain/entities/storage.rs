/// Доменная сущность "Хранилище"
/// Представляет основное хранилище (например, гараж, квартира, дача)
/// Содержит коллекцию коробок и предоставляет методы для работы с ними

use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use uuid::Uuid;
use validator::Validate;

/// Основная сущность хранилища
#[derive(Debug, Clone, Serialize, Deserialize, Validate)]
pub struct Storage {
    /// Уникальный идентификатор хранилища
    pub id: Uuid,
    
    /// Название хранилища (например, "Гараж", "Квартира")
    #[validate(length(min = 1, max = 100, message = "Название хранилища должно быть от 1 до 100 символов"))]
    pub name: String,
    
    /// Описание хранилища (необязательное поле)
    #[validate(length(max = 500, message = "Описание не должно превышать 500 символов"))]
    pub description: Option<String>,
    
    /// Дата создания хранилища
    pub created_at: DateTime<Utc>,
    
    /// Дата последнего обновления
    pub updated_at: DateTime<Utc>,
    
    /// Количество коробок в хранилище (вычисляемое поле)
    pub boxes_count: u32,
    
    /// Общее количество предметов во всех коробках (вычисляемое поле)
    pub total_items_count: u32,
    
    /// Процент заполненности хранилища (0-100)
    pub fill_percentage: f32,
}

impl Storage {
    /// Создает новое хранилище
    /// 
    /// # Аргументы
    /// * `name` - Название хранилища
    /// * `description` - Описание хранилища (опционально)
    /// 
    /// # Возвращает
    /// * `Result<Storage, validator::ValidationErrors>` - Новое хранилище или ошибки валидации
    pub fn new(name: String, description: Option<String>) -> Result<Self, validator::ValidationErrors> {
        let storage = Self {
            id: Uuid::new_v4(),
            name,
            description,
            created_at: Utc::now(),
            updated_at: Utc::now(),
            boxes_count: 0,
            total_items_count: 0,
            fill_percentage: 0.0,
        };
        
        // Валидация полей
        storage.validate()?;
        Ok(storage)
    }
    
    /// Обновляет название хранилища
    /// 
    /// # Аргументы
    /// * `name` - Новое название
    /// 
    /// # Возвращает
    /// * `Result<(), validator::ValidationErrors>` - Успех или ошибки валидации
    pub fn update_name(&mut self, name: String) -> Result<(), validator::ValidationErrors> {
        // Создаем временную копию для валидации
        let temp_storage = Self {
            name: name.clone(),
            ..self.clone()
        };
        
        temp_storage.validate()?;
        
        // Если валидация прошла успешно, обновляем поля
        self.name = name;
        self.updated_at = Utc::now();
        
        Ok(())
    }
    
    /// Обновляет описание хранилища
    /// 
    /// # Аргументы
    /// * `description` - Новое описание
    /// 
    /// # Возвращает
    /// * `Result<(), validator::ValidationErrors>` - Успех или ошибки валидации
    pub fn update_description(&mut self, description: Option<String>) -> Result<(), validator::ValidationErrors> {
        // Создаем временную копию для валидации
        let temp_storage = Self {
            description: description.clone(),
            ..self.clone()
        };
        
        temp_storage.validate()?;
        
        // Если валидация прошла успешно, обновляем поля
        self.description = description;
        self.updated_at = Utc::now();
        
        Ok(())
    }
    
    /// Обновляет статистические данные хранилища
    /// 
    /// # Аргументы
    /// * `boxes_count` - Количество коробок
    /// * `total_items_count` - Общее количество предметов
    /// * `fill_percentage` - Процент заполненности
    pub fn update_statistics(&mut self, boxes_count: u32, total_items_count: u32, fill_percentage: f32) {
        self.boxes_count = boxes_count;
        self.total_items_count = total_items_count;
        self.fill_percentage = fill_percentage.max(0.0).min(100.0); // Ограничиваем от 0 до 100
        self.updated_at = Utc::now();
    }
    
    /// Возвращает возраст хранилища в днях
    pub fn age_in_days(&self) -> i64 {
        (Utc::now() - self.created_at).num_days()
    }
    
    /// Проверяет, пустое ли хранилище
    pub fn is_empty(&self) -> bool {
        self.boxes_count == 0 && self.total_items_count == 0
    }
    
    /// Проверяет, заполнено ли хранилище более чем на заданный процент
    pub fn is_filled_more_than(&self, percentage: f32) -> bool {
        self.fill_percentage > percentage
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_create_new_storage() {
        let storage = Storage::new(
            "Тестовое хранилище".to_string(),
            Some("Описание тестового хранилища".to_string())
        );
        
        assert!(storage.is_ok());
        let storage = storage.unwrap();
        assert_eq!(storage.name, "Тестовое хранилище");
        assert!(storage.description.is_some());
        assert_eq!(storage.boxes_count, 0);
        assert_eq!(storage.total_items_count, 0);
        assert_eq!(storage.fill_percentage, 0.0);
    }

    #[test]
    fn test_storage_validation() {
        // Тест с пустым названием
        let result = Storage::new("".to_string(), None);
        assert!(result.is_err());
        
        // Тест с очень длинным названием
        let long_name = "a".repeat(101);
        let result = Storage::new(long_name, None);
        assert!(result.is_err());
    }

    #[test]
    fn test_update_name() {
        let mut storage = Storage::new("Старое название".to_string(), None).unwrap();
        let result = storage.update_name("Новое название".to_string());
        
        assert!(result.is_ok());
        assert_eq!(storage.name, "Новое название");
    }

    #[test]
    fn test_update_statistics() {
        let mut storage = Storage::new("Тестовое хранилище".to_string(), None).unwrap();
        storage.update_statistics(5, 25, 75.5);
        
        assert_eq!(storage.boxes_count, 5);
        assert_eq!(storage.total_items_count, 25);
        assert_eq!(storage.fill_percentage, 75.5);
    }

    #[test]
    fn test_is_empty() {
        let storage = Storage::new("Пустое хранилище".to_string(), None).unwrap();
        assert!(storage.is_empty());
        
        let mut filled_storage = Storage::new("Заполненное хранилище".to_string(), None).unwrap();
        filled_storage.update_statistics(1, 1, 10.0);
        assert!(!filled_storage.is_empty());
    }

    #[test]
    fn test_fill_percentage_bounds() {
        let mut storage = Storage::new("Тестовое хранилище".to_string(), None).unwrap();
        
        // Тест с превышением 100%
        storage.update_statistics(1, 1, 150.0);
        assert_eq!(storage.fill_percentage, 100.0);
        
        // Тест с отрицательным значением
        storage.update_statistics(1, 1, -10.0);
        assert_eq!(storage.fill_percentage, 0.0);
    }
}