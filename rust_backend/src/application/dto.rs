/// Data Transfer Objects для передачи данных между слоями
/// Содержат структуры для сериализации/десериализации данных для API

use serde::{Deserialize, Serialize};
use chrono::Utc;

/// DTO для создания нового хранилища
#[derive(Debug, Serialize, Deserialize)]
pub struct CreateStorageRequest {
    pub name: String,
    pub description: Option<String>,
}

/// DTO для обновления хранилища
#[derive(Debug, Serialize, Deserialize)]
pub struct UpdateStorageRequest {
    pub id: String,
    pub name: String,
    pub description: Option<String>,
}

/// DTO для создания новой коробки
#[derive(Debug, Serialize, Deserialize)]
pub struct CreateStorageBoxRequest {
    pub storage_id: String,
    pub name: String,
    pub description: Option<String>,
    pub image_path: Option<String>,
    pub max_capacity: Option<u32>,
}

/// DTO для обновления коробки
#[derive(Debug, Serialize, Deserialize)]
pub struct UpdateStorageBoxRequest {
    pub id: String,
    pub name: String,
    pub description: Option<String>,
    pub image_path: Option<String>,
    pub max_capacity: Option<u32>,
}

/// DTO для ответа с информацией о хранилище
#[derive(Debug, Serialize, Deserialize)]
pub struct StorageResponse {
    pub id: String,
    pub name: String,
    pub description: Option<String>,
    pub created_at: String,
    pub updated_at: String,
    pub boxes_count: u32,
    pub total_items_count: u32,
    pub fill_percentage: f32,
}

impl From<crate::domain::entities::Storage> for StorageResponse {
    fn from(storage: crate::domain::entities::Storage) -> Self {
        Self {
            id: storage.id.to_string(),
            name: storage.name,
            description: storage.description,
            created_at: storage.created_at.to_rfc3339(),
            updated_at: storage.updated_at.to_rfc3339(),
            boxes_count: storage.boxes_count,
            total_items_count: storage.total_items_count,
            fill_percentage: storage.fill_percentage,
        }
    }
}

/// DTO для ответа с информацией о коробке
#[derive(Debug, Serialize, Deserialize)]
pub struct StorageBoxResponse {
    pub id: String,
    pub storage_id: String,
    pub name: String,
    pub description: Option<String>,
    pub image_path: Option<String>,
    pub created_at: String,
    pub updated_at: String,
    pub items_count: u32,
    pub fill_percentage: f32,
    pub max_capacity: Option<u32>,
}

impl From<crate::domain::entities::StorageBox> for StorageBoxResponse {
    fn from(storage_box: crate::domain::entities::StorageBox) -> Self {
        let fill_percentage = storage_box.fill_percentage();
        Self {
            id: storage_box.id.to_string(),
            storage_id: storage_box.storage_id.to_string(),
            name: storage_box.name,
            description: storage_box.description,
            image_path: storage_box.image_path,
            created_at: storage_box.created_at.to_rfc3339(),
            updated_at: storage_box.updated_at.to_rfc3339(),
            items_count: storage_box.items_count,
            fill_percentage,
            max_capacity: storage_box.max_capacity,
        }
    }
}

/// DTO для ответа с информацией о предмете
#[derive(Debug, Serialize, Deserialize)]
pub struct ItemResponse {
    pub id: String,
    pub box_id: String,
    pub name: String,
    pub description: Option<String>,
    pub created_at: String,
    pub updated_at: String,
    pub image_path: Option<String>,
    pub metadata: Option<serde_json::Value>,
}

impl From<crate::domain::entities::Item> for ItemResponse {
    fn from(item: crate::domain::entities::Item) -> Self {
        // Create metadata from item fields for Flutter compatibility
        let metadata = serde_json::json!({
            "quantity": item.quantity,
            "estimated_value": item.estimated_value,
            "purchase_date": item.purchase_date.map(|d| d.to_rfc3339()),
            "purchase_location": item.purchase_location,
            "condition": item.condition,
            "expiry_date": item.expiry_date.map(|d| d.to_rfc3339()),
            "notes": item.notes,
            "tags": item.tags
        });
        
        // Log detailed information about the item being converted
        log::info!("Converting Item to ItemResponse - item.id: {}", item.id);
        log::info!("Converting Item to ItemResponse - item.title: {}", item.title);
        log::info!("Converting Item to ItemResponse - item.image_path: {:?}", item.image_path);
        log::info!("Converting Item to ItemResponse - item.description: {:?}", item.description);
        
        let response = Self {
            id: item.id.to_string(),
            box_id: item.box_id.to_string(),
            name: item.title,
            description: item.description,
            created_at: item.created_at.to_rfc3339(),
            updated_at: item.updated_at.to_rfc3339(),
            image_path: item.image_path.clone(), // Clone for logging
            metadata: Some(metadata),
        };
        
        // Log the response's image_path for debugging
        log::info!("ItemResponse image_path: {:?}", response.image_path);
        
        response
    }
}

/// DTO для списка хранилищ
#[derive(Debug, Serialize, Deserialize)]
pub struct StorageListResponse {
    pub storages: Vec<StorageResponse>,
    pub total_count: u64,
    pub page: u32,
    pub page_size: u32,
}

/// DTO для списка коробок
#[derive(Debug, Serialize, Deserialize)]
pub struct StorageBoxListResponse {
    pub boxes: Vec<StorageBoxResponse>,
    pub storage_id: String,
    pub total_count: u64,
}

/// DTO для списка предметов
#[derive(Debug, Serialize, Deserialize)]
pub struct ItemListResponse {
    pub items: Vec<ItemResponse>,
    pub box_id: String,
    pub total_count: u64,
}

/// DTO для статистики хранилищ (для экрана FrameShowList)
#[derive(Debug, Serialize, Deserialize)]
pub struct StorageStatsResponse {
    pub total_storages: u64,
    pub total_boxes: u32,
    pub total_items: u32,
    pub average_fill_percentage: f32,
}

/// DTO для поискового запроса
#[derive(Debug, Serialize, Deserialize)]
pub struct SearchRequest {
    pub query: String,
    pub limit: Option<u32>,
}

/// DTO для поиска коробок
#[derive(Debug, Serialize, Deserialize)]
pub struct SearchBoxRequest {
    pub query: String,
    pub storage_id: Option<String>,
    pub limit: Option<u32>,
}

/// DTO для результатов поиска
#[derive(Debug, Serialize, Deserialize)]
pub struct SearchResponse {
    pub query: String,
    pub results: Vec<StorageResponse>,
    pub total_found: u64,
}

/// DTO для результатов поиска коробок
#[derive(Debug, Serialize, Deserialize)]
pub struct SearchBoxResponse {
    pub query: String,
    pub storage_id: Option<String>,
    pub results: Vec<StorageBoxResponse>,
    pub total_found: u64,
}

/// DTO для ошибок API
#[derive(Debug, Serialize, Deserialize)]
pub struct ErrorResponse {
    pub error: String,
    pub message: String,
    pub timestamp: String,
}

impl ErrorResponse {
    pub fn new(error: String, message: String) -> Self {
        Self {
            error,
            message,
            timestamp: Utc::now().to_rfc3339(),
        }
    }
    
    pub fn from_database_error(err: &crate::infrastructure::errors::DatabaseError) -> Self {
        Self::new(
            "DatabaseError".to_string(),
            err.to_string(),
        )
    }
}