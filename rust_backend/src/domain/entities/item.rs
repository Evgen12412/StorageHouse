/// Доменная сущность "Предмет"
/// Представляет отдельный предмет, хранящийся в коробке
/// Содержит основную информацию о предмете и его местоположении

use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use uuid::Uuid;
use validator::Validate;

/// Доменная сущность предмета
#[derive(Debug, Clone, Serialize, Deserialize, Validate)]
pub struct Item {
    /// Уникальный идентификатор предмета
    pub id: Uuid,
    
    /// Идентификатор коробки, в которой находится предмет
    pub box_id: Uuid,
    
    /// Название предмета (например, "Молоток", "Зимняя куртка")
    #[validate(length(min = 1, max = 100, message = "Название предмета должно быть от 1 до 100 символов"))]
    pub title: String,
    
    /// Подробное описание предмета (необязательное поле)
    #[validate(length(max = 1000, message = "Описание не должно превышать 1000 символов"))]
    pub description: Option<String>,
    
    /// Путь к изображению предмета (необязательное поле)
    pub image_path: Option<String>,
    
    /// Дата создания записи о предмете
    pub created_at: DateTime<Utc>,
    
    /// Дата последнего обновления
    pub updated_at: DateTime<Utc>,
    
    /// Теги для категоризации предмета (например, "инструмент", "электроника")
    pub tags: Vec<String>,
    
    /// Количество единиц данного предмета (по умолчанию 1)
    #[validate(range(min = 1, message = "Количество должно быть больше 0"))]
    pub quantity: u32,
    
    /// Примерная стоимость предмета (опционально)
    #[validate(range(min = 0.0, message = "Стоимость не может быть отрицательной"))]
    pub estimated_value: Option<f64>,
    
    /// Дата покупки предмета (опционально)
    pub purchase_date: Option<DateTime<Utc>>,
    
    /// Место покупки (опционально)
    #[validate(length(max = 200, message = "Место покупки не должно превышать 200 символов"))]
    pub purchase_location: Option<String>,
    
    /// Состояние предмета (например, "новое", "хорошее", "изношенное")
    #[validate(length(max = 50, message = "Состояние не должно превышать 50 символов"))]
    pub condition: Option<String>,
    
    /// Срок годности или важная дата (опционально)
    pub expiry_date: Option<DateTime<Utc>>,
    
    /// Заметки пользователя о предмете
    #[validate(length(max = 500, message = "Заметки не должны превышать 500 символов"))]
    pub notes: Option<String>,
}

impl Item {
    /// Создает новый предмет
    /// 
    /// # Аргументы
    /// * `box_id` - Идентификатор коробки, в которой будет храниться предмет
    /// * `title` - Название предмета
    /// * `description` - Описание предмета (опционально)
    /// * `quantity` - Количество единиц предмета (по умолчанию 1)
    /// 
    /// # Возвращает
    /// * `Result<Item, validator::ValidationErrors>` - Новый предмет или ошибки валидации
    pub fn new(
        box_id: Uuid,
        title: String,
        description: Option<String>,
        quantity: Option<u32>,
    ) -> Result<Self, validator::ValidationErrors> {
        let item = Self {
            id: Uuid::new_v4(),
            box_id,
            title,
            description,
            image_path: None,
            created_at: Utc::now(),
            updated_at: Utc::now(),
            tags: Vec::new(),
            quantity: quantity.unwrap_or(1),
            estimated_value: None,
            purchase_date: None,
            purchase_location: None,
            condition: None,
            expiry_date: None,
            notes: None,
        };
        
        // Валидация полей
        item.validate()?;
        Ok(item)
    }
    
    /// Создает новый предмет с полной информацией
    /// 
    /// # Аргументы
    /// * `box_id` - Идентификатор коробки
    /// * `title` - Название предмета
    /// * `description` - Описание предмета
    /// * `image_path` - Путь к изображению
    /// * `quantity` - Количество единиц
    /// * `estimated_value` - Примерная стоимость
    /// * `tags` - Теги для категоризации
    /// 
    /// # Возвращает
    /// * `Result<Item, validator::ValidationErrors>` - Новый предмет или ошибки валидации
    #[allow(clippy::too_many_arguments)]
    pub fn new_detailed(
        box_id: Uuid,
        title: String,
        description: Option<String>,
        image_path: Option<String>,
        quantity: u32,
        estimated_value: Option<f64>,
        tags: Vec<String>,
    ) -> Result<Self, validator::ValidationErrors> {
        let item = Self {
            id: Uuid::new_v4(),
            box_id,
            title,
            description,
            image_path,
            created_at: Utc::now(),
            updated_at: Utc::now(),
            tags,
            quantity,
            estimated_value,
            purchase_date: None,
            purchase_location: None,
            condition: None,
            expiry_date: None,
            notes: None,
        };
        
        // Валидация полей
        item.validate()?;
        Ok(item)
    }
    
    /// Обновляет название предмета
    /// 
    /// # Аргументы
    /// * `title` - Новое название
    /// 
    /// # Возвращает
    /// * `Result<(), validator::ValidationErrors>` - Успех или ошибки валидации
    pub fn update_title(&mut self, title: String) -> Result<(), validator::ValidationErrors> {
        // Создаем временную копию для валидации
        let temp_item = Self {
            title: title.clone(),
            ..self.clone()
        };
        
        temp_item.validate()?;
        
        // Если валидация прошла успешно, обновляем поля
        self.title = title;
        self.updated_at = Utc::now();
        
        Ok(())
    }
    
    /// Обновляет описание предмета
    /// 
    /// # Аргументы
    /// * `description` - Новое описание
    /// 
    /// # Возвращает
    /// * `Result<(), validator::ValidationErrors>` - Успех или ошибки валидации
    pub fn update_description(&mut self, description: Option<String>) -> Result<(), validator::ValidationErrors> {
        // Создаем временную копию для валидации
        let temp_item = Self {
            description: description.clone(),
            ..self.clone()
        };
        
        temp_item.validate()?;
        
        // Если валидация прошла успешно, обновляем поля
        self.description = description;
        self.updated_at = Utc::now();
        
        Ok(())
    }
    
    /// Обновляет количество предметов
    /// 
    /// # Аргументы
    /// * `quantity` - Новое количество
    /// 
    /// # Возвращает
    /// * `Result<(), validator::ValidationErrors>` - Успех или ошибки валидации
    pub fn update_quantity(&mut self, quantity: u32) -> Result<(), validator::ValidationErrors> {
        // Создаем временную копию для валидации
        let temp_item = Self {
            quantity,
            ..self.clone()
        };
        
        temp_item.validate()?;
        
        // Если валидация прошла успешно, обновляем поля
        self.quantity = quantity;
        self.updated_at = Utc::now();
        
        Ok(())
    }
    
    /// Обновляет изображение предмета
    /// 
    /// # Аргументы
    /// * `image_path` - Новый путь к изображению
    pub fn update_image(&mut self, image_path: Option<String>) {
        self.image_path = image_path;
        self.updated_at = Utc::now();
    }
    
    /// Добавляет тег к предмету
    /// 
    /// # Аргументы
    /// * `tag` - Новый тег
    pub fn add_tag(&mut self, tag: String) {
        if !self.tags.contains(&tag) {
            self.tags.push(tag);
            self.updated_at = Utc::now();
        }
    }
    
    /// Удаляет тег у предмета
    /// 
    /// # Аргументы
    /// * `tag` - Тег для удаления
    pub fn remove_tag(&mut self, tag: &str) {
        if let Some(pos) = self.tags.iter().position(|x| x == tag) {
            self.tags.remove(pos);
            self.updated_at = Utc::now();
        }
    }
    
    /// Проверяет, содержит ли предмет указанный тег
    /// 
    /// # Аргументы
    /// * `tag` - Тег для проверки
    /// 
    /// # Возвращает
    /// * `bool` - true, если тег найден
    pub fn has_tag(&self, tag: &str) -> bool {
        self.tags.contains(&tag.to_string())
    }
    
    /// Устанавливает информацию о покупке
    /// 
    /// # Аргументы
    /// * `purchase_date` - Дата покупки
    /// * `purchase_location` - Место покупки
    /// * `estimated_value` - Стоимость
    pub fn set_purchase_info(
        &mut self,
        purchase_date: Option<DateTime<Utc>>,
        purchase_location: Option<String>,
        estimated_value: Option<f64>,
    ) -> Result<(), validator::ValidationErrors> {
        // Создаем временную копию для валидации
        let temp_item = Self {
            purchase_location: purchase_location.clone(),
            estimated_value,
            ..self.clone()
        };
        
        temp_item.validate()?;
        
        // Если валидация прошла успешно, обновляем поля
        self.purchase_date = purchase_date;
        self.purchase_location = purchase_location;
        self.estimated_value = estimated_value;
        self.updated_at = Utc::now();
        
        Ok(())
    }
    
    /// Устанавливает состояние предмета
    /// 
    /// # Аргументы
    /// * `condition` - Состояние предмета
    pub fn set_condition(&mut self, condition: Option<String>) -> Result<(), validator::ValidationErrors> {
        // Создаем временную копию для валидации
        let temp_item = Self {
            condition: condition.clone(),
            ..self.clone()
        };
        
        temp_item.validate()?;
        
        // Если валидация прошла успешно, обновляем поля
        self.condition = condition;
        self.updated_at = Utc::now();
        
        Ok(())
    }
    
    /// Устанавливает срок годности
    /// 
    /// # Аргументы
    /// * `expiry_date` - Срок годности
    pub fn set_expiry_date(&mut self, expiry_date: Option<DateTime<Utc>>) {
        self.expiry_date = expiry_date;
        self.updated_at = Utc::now();
    }
    
    /// Устанавливает заметки
    /// 
    /// # Аргументы
    /// * `notes` - Заметки пользователя
    pub fn set_notes(&mut self, notes: Option<String>) -> Result<(), validator::ValidationErrors> {
        // Создаем временную копию для валидации
        let temp_item = Self {
            notes: notes.clone(),
            ..self.clone()
        };
        
        temp_item.validate()?;
        
        // Если валидация прошла успешно, обновляем поля
        self.notes = notes;
        self.updated_at = Utc::now();
        
        Ok(())
    }
    
    /// Проверяет, истек ли срок годности предмета
    pub fn is_expired(&self) -> bool {
        if let Some(expiry) = self.expiry_date {
            Utc::now() > expiry
        } else {
            false
        }
    }
    
    /// Возвращает количество дней до истечения срока годности
    /// Отрицательное значение означает, что срок уже истек
    pub fn days_until_expiry(&self) -> Option<i64> {
        self.expiry_date.map(|expiry| (expiry - Utc::now()).num_days())
    }
    
    /// Возвращает возраст предмета в днях
    pub fn age_in_days(&self) -> i64 {
        (Utc::now() - self.created_at).num_days()
    }
    
    /// Переносит предмет в другую коробку
    /// 
    /// # Аргументы
    /// * `new_box_id` - Идентификатор новой коробки
    pub fn move_to_box(&mut self, new_box_id: Uuid) {
        self.box_id = new_box_id;
        self.updated_at = Utc::now();
    }
    
    /// Вычисляет общую стоимость с учетом количества
    pub fn total_value(&self) -> Option<f64> {
        self.estimated_value.map(|value| value * self.quantity as f64)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_create_new_item() {
        let box_id = Uuid::new_v4();
        let item = Item::new(
            box_id,
            "Тестовый предмет".to_string(),
            Some("Описание тестового предмета".to_string()),
            Some(2),
        );
        
        assert!(item.is_ok());
        let item = item.unwrap();
        assert_eq!(item.box_id, box_id);
        assert_eq!(item.title, "Тестовый предмет");
        assert!(item.description.is_some());
        assert_eq!(item.quantity, 2);
        assert!(item.tags.is_empty());
    }

    #[test]
    fn test_item_validation() {
        let box_id = Uuid::new_v4();
        
        // Тест с пустым названием
        let result = Item::new(box_id, "".to_string(), None, Some(1));
        assert!(result.is_err());
        
        // Тест с нулевым количеством
        let result = Item::new(box_id, "Тест".to_string(), None, Some(0));
        assert!(result.is_err());
    }

    #[test]
    fn test_add_and_remove_tags() {
        let box_id = Uuid::new_v4();
        let mut item = Item::new(
            box_id,
            "Тестовый предмет".to_string(),
            None,
            Some(1),
        ).unwrap();
        
        // Добавляем теги
        item.add_tag("электроника".to_string());
        item.add_tag("инструмент".to_string());
        assert_eq!(item.tags.len(), 2);
        assert!(item.has_tag("электроника"));
        assert!(item.has_tag("инструмент"));
        
        // Пытаемся добавить существующий тег
        item.add_tag("электроника".to_string());
        assert_eq!(item.tags.len(), 2); // Количество не должно измениться
        
        // Удаляем тег
        item.remove_tag("электроника");
        assert_eq!(item.tags.len(), 1);
        assert!(!item.has_tag("электроника"));
        assert!(item.has_tag("инструмент"));
    }

    #[test]
    fn test_purchase_info() {
        let box_id = Uuid::new_v4();
        let mut item = Item::new(
            box_id,
            "Тестовый предмет".to_string(),
            None,
            Some(1),
        ).unwrap();
        
        let purchase_date = Some(Utc::now());
        let result = item.set_purchase_info(
            purchase_date,
            Some("Интернет-магазин".to_string()),
            Some(1500.0),
        );
        
        assert!(result.is_ok());
        assert_eq!(item.purchase_date, purchase_date);
        assert_eq!(item.purchase_location, Some("Интернет-магазин".to_string()));
        assert_eq!(item.estimated_value, Some(1500.0));
    }

    #[test]
    fn test_expiry_date() {
        let box_id = Uuid::new_v4();
        let mut item = Item::new(
            box_id,
            "Продукт".to_string(),
            None,
            Some(1),
        ).unwrap();
        
        // Устанавливаем срок годности в прошлом
        let past_date = Utc::now() - chrono::Duration::days(5);
        item.set_expiry_date(Some(past_date));
        assert!(item.is_expired());
        assert!(item.days_until_expiry().unwrap() < 0);
        
        // Устанавливаем срок годности в будущем
        let future_date = Utc::now() + chrono::Duration::days(10);
        item.set_expiry_date(Some(future_date));
        assert!(!item.is_expired());
        assert!(item.days_until_expiry().unwrap() > 0);
    }

    #[test]
    fn test_total_value() {
        let box_id = Uuid::new_v4();
        let mut item = Item::new(
            box_id,
            "Тестовый предмет".to_string(),
            None,
            Some(3),
        ).unwrap();
        
        // Без установленной стоимости
        assert_eq!(item.total_value(), None);
        
        // С установленной стоимостью
        let _ = item.set_purchase_info(None, None, Some(100.0));
        assert_eq!(item.total_value(), Some(300.0)); // 3 * 100.0
    }

    #[test]
    fn test_move_to_box() {
        let old_box_id = Uuid::new_v4();
        let new_box_id = Uuid::new_v4();
        
        let mut item = Item::new(
            old_box_id,
            "Тестовый предмет".to_string(),
            None,
            Some(1),
        ).unwrap();
        
        assert_eq!(item.box_id, old_box_id);
        
        item.move_to_box(new_box_id);
        assert_eq!(item.box_id, new_box_id);
    }
}