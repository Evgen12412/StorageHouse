use uuid::Uuid;
use validator::Validate;
use std::collections::HashMap;
use chrono::{DateTime, Utc};
use serde::{Serialize, Deserialize};
use std::fs::File;
use std::path::Path;
use std::error::Error;
use colored::Colorize;
use std::fs;

#[derive(Debug, Serialize, Deserialize)]
struct AppData {
    storages: Vec<Storage>,
}

#[derive(Debug, Serialize, Deserialize, Validate, Clone)]
pub struct Storage {
    #[validate(length(min = 1, max = 100))]
    pub name: String,
    #[validate(length(min = 1, max = 100))]
    pub comment: Option<String>,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
    pub box_list: HashMap<String, BoxStorage>,
}

impl Storage {
    pub fn new(
        name: String, 
        comment: Option<String>
    ) -> Result<Self, validator::ValidationErrors> {
        let storage = Self {
            name,
            comment,
            created_at: Utc::now(),
            updated_at: Utc::now(),
            box_list: HashMap::new(),
        };
        storage.validate()?;
        Ok(storage)
    }
    pub fn add_boxstorage(&mut self, boxstorage: BoxStorage, title: String) {
        self.box_list.insert(title, boxstorage);
        self.updated_at = Utc::now();  
    }

    pub fn get_box_mut(&mut self, box_name: &str) -> Option<&mut BoxStorage> {
        self.box_list.get_mut(box_name)
    }

    pub fn update_name(&mut self, name: String) -> Result<(), validator::ValidationErrors> {
        // Создаем временную копию для валидации
        let temp_storage = Storage {
            name: name.clone(),
            comment: self.comment.clone(),
            created_at: self.created_at,
            updated_at: self.updated_at,
            box_list: self.box_list.clone(),
        };
        
        temp_storage.validate()?;
        
        // Если валидация прошла успешно, обновляем поля
        self.name = name;
        self.updated_at = Utc::now();
        
        Ok(())
    }
    

    pub fn clear_storage(&mut self) {
        self.name = String::new();
        self.comment = None;
        self.box_list.clear();
        self.updated_at = Utc::now();
    }
}

#[derive(Debug, Serialize, Deserialize, Validate, Clone)]
pub struct BoxStorage {
    id: Uuid,
    #[validate(length(min = 1, max = 100))]
    pub name: String,
    pub total_object: u32,
    pub status: BoxStorageStatus,
    pub image_box_storage: Option<String>,
    #[validate(length(min = 1, max = 100))]
    pub comment: Option<String>,
    pub product: Vec<Object>,
}

impl BoxStorage {
    pub fn new(
        name: String,
        status: BoxStorageStatus,
        image_box_storage: String,
        comment: Option<String>,
        product: Vec<Object>,
    ) -> Result<Self, validator::ValidationErrors> {
        let mut  boxstorage = Self {
            id: Uuid::new_v4(),
            name,
            total_object : product.len() as u32,
            status,
            image_box_storage,
            comment,
            product,
        };
        boxstorage.validate()?;
        boxstorage.update_status();
        Ok(boxstorage)
    }
    pub fn add_item(&mut self, object: Object) -> Result<(), Box<dyn std::error::Error>> {
        self.product.push(object);
        self.total_object = self.product.len() as u32;
        
        // Автоматически обновляем статус коробки
        self.update_status();
        Ok(())
    }
    
    fn update_status(&mut self) {
        self.status = match self.product.len() {
            0 => BoxStorageStatus::Empty,
            len if len >= 10 => BoxStorageStatus::Full, // Предположим, что 10 - максимальная вместимость
            _ => BoxStorageStatus::Free,
        };
    }

        pub fn update_name(&mut self, name: String) -> Result<(), validator::ValidationErrors> {
        // Создаем временную копию для валидации
        let temp_storage = BoxStorage {
            name: name.clone(),
            comment: self.comment.clone(),
            product: self.product.clone(),
        };
        
        temp_storage.validate()?;
        
        // Если валидация прошла успешно, обновляем поля
        self.name = name;
        
        Ok(())
    }
}

#[derive(Debug, Serialize, Deserialize,  Clone)]
pub enum BoxStorageStatus {
    Empty,
    Full,
    Free,
}

#[derive(Debug, Serialize, Deserialize, Validate, Clone)]
pub struct Object {
    id: Uuid,
    pub title: String,
    pub image_object: Option<String>,
    #[validate(length(min = 1, max = 100))]
    pub comment: Option<String>,
}

impl Object {
    pub fn new(
        title: String,
        image_object: Option<String>,
        comment: Option<String>,
    )-> Result<Self, validator::ValidationErrors> {
        let object = Self {
            id: Uuid::new_v4(),
            title,
            image_object,
            comment,
        };
        object.validate();
        Ok(object)
    }
}