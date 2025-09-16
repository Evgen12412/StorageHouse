/// Сервисы приложения для координации use cases и инфраструктуры
/// Предоставляют высокоуровневый API для интеграции с внешними системами

use std::sync::Arc;
use crate::application::use_cases::*;
use crate::application::dto::*;
use crate::domain::repositories::{StorageRepository, StorageBoxRepository};
use crate::infrastructure::errors::{DatabaseError, DatabaseResult};

/// Основной сервис для работы с хранилищами
/// Используется для интеграции с Flutter через FFI
pub struct StorageService {
    create_storage_use_case: CreateStorageUseCase,
    get_storage_list_use_case: GetStorageListUseCase,
    get_storage_by_id_use_case: GetStorageByIdUseCase,
    update_storage_use_case: UpdateStorageUseCase,
    delete_storage_use_case: DeleteStorageUseCase,
    search_storages_use_case: SearchStoragesUseCase,
}

impl StorageService {
    /// Создает новый экземпляр сервиса
    pub fn new(storage_repository: Arc<dyn StorageRepository>) -> Self {
        Self {
            create_storage_use_case: CreateStorageUseCase::new(storage_repository.clone()),
            get_storage_list_use_case: GetStorageListUseCase::new(storage_repository.clone()),
            get_storage_by_id_use_case: GetStorageByIdUseCase::new(storage_repository.clone()),
            update_storage_use_case: UpdateStorageUseCase::new(storage_repository.clone()),
            delete_storage_use_case: DeleteStorageUseCase::new(storage_repository.clone()),
            search_storages_use_case: SearchStoragesUseCase::new(storage_repository),
        }
    }
    
    /// Создает новое хранилище
    pub async fn create_storage(&self, request: CreateStorageRequest) -> DatabaseResult<StorageResponse> {
        let storage = self.create_storage_use_case
            .execute(request.name, request.description)
            .await?;
        
        Ok(StorageResponse::from(storage))
    }
    
    /// Получает список хранилищ (основной метод для FrameShowList)
    pub async fn get_storage_list(&self, page: Option<u32>, page_size: Option<u32>) -> DatabaseResult<StorageListResponse> {
        let page = page.unwrap_or(0);
        let page_size = page_size.unwrap_or(20);
        let offset = page * page_size;
        
        let storages = self.get_storage_list_use_case
            .execute(Some(page_size), Some(offset))
            .await?;
        
        // TODO: Получить общее количество через отдельный use case
        let total_count = storages.len() as u64;
        
        let storage_responses: Vec<StorageResponse> = storages
            .into_iter()
            .map(StorageResponse::from)
            .collect();
        
        Ok(StorageListResponse {
            storages: storage_responses,
            total_count,
            page,
            page_size,
        })
    }
    
    /// Получает хранилище по ID
    pub async fn get_storage_by_id(&self, id: String) -> DatabaseResult<Option<StorageResponse>> {
        let uuid = uuid::Uuid::parse_str(&id)
            .map_err(|e| DatabaseError::uuid_error(format!("Invalid UUID: {}", e)))?;
        
        let storage = self.get_storage_by_id_use_case
            .execute(uuid)
            .await?;
        
        Ok(storage.map(StorageResponse::from))
    }
    
    /// Обновляет хранилище
    pub async fn update_storage(&self, request: UpdateStorageRequest) -> DatabaseResult<StorageResponse> {
        let id = uuid::Uuid::parse_str(&request.id)
            .map_err(|e| DatabaseError::uuid_error(format!("Invalid UUID: {}", e)))?;
        
        // Сначала получаем существующее хранилище
        let mut storage = self.get_storage_by_id_use_case
            .execute(id)
            .await?
            .ok_or_else(|| DatabaseError::not_found("Storage", request.id.clone()))?;
        
        // Обновляем поля
        storage.update_name(request.name)?;
        storage.update_description(request.description)?;
        
        // Сохраняем изменения
        let updated_storage = self.update_storage_use_case
            .execute(storage)
            .await?;
        
        Ok(StorageResponse::from(updated_storage))
    }
    
    /// Удаляет хранилище
    pub async fn delete_storage(&self, id: String) -> DatabaseResult<bool> {
        let uuid = uuid::Uuid::parse_str(&id)
            .map_err(|e| DatabaseError::uuid_error(format!("Invalid UUID: {}", e)))?;
        
        self.delete_storage_use_case.execute(uuid).await
    }
    
    /// Ищет хранилища по названию
    pub async fn search_storages(&self, request: SearchRequest) -> DatabaseResult<SearchResponse> {
        let storages = self.search_storages_use_case
            .execute(request.query.clone())
            .await?;
        
        let storage_responses: Vec<StorageResponse> = storages
            .into_iter()
            .map(StorageResponse::from)
            .collect();
        
        let total_found = storage_responses.len() as u64;
        
        Ok(SearchResponse {
            query: request.query,
            results: storage_responses,
            total_found,
        })
    }
    
    /// Получает общую статистику хранилищ
    pub async fn get_storage_stats(&self) -> DatabaseResult<StorageStatsResponse> {
        // Получаем все хранилища без пагинации
        let storages = self.get_storage_list_use_case
            .execute(None, None)
            .await?;
        
        let total_storages = storages.len() as u64;
        let total_boxes: u32 = storages.iter().map(|s| s.boxes_count).sum();
        let total_items: u32 = storages.iter().map(|s| s.total_items_count).sum();
        
        let average_fill_percentage = if total_storages > 0 {
            storages.iter().map(|s| s.fill_percentage).sum::<f32>() / total_storages as f32
        } else {
            0.0
        };
        
        Ok(StorageStatsResponse {
            total_storages,
            total_boxes,
            total_items,
            average_fill_percentage,
        })
    }
}

/// Основной сервис для работы с коробками хранения
/// Используется для интеграции с Flutter через FFI
pub struct StorageBoxService {
    create_box_use_case: CreateStorageBoxUseCase,
    get_boxes_by_storage_use_case: GetBoxesByStorageUseCase,
    get_box_by_id_use_case: GetStorageBoxByIdUseCase,
    update_box_use_case: UpdateStorageBoxUseCase,
    delete_box_use_case: DeleteStorageBoxUseCase,
    search_boxes_use_case: SearchStorageBoxesUseCase,
}

impl StorageBoxService {
    /// Создает новый экземпляр сервиса
    pub fn new(box_repository: Arc<dyn StorageBoxRepository>) -> Self {
        Self {
            create_box_use_case: CreateStorageBoxUseCase::new(box_repository.clone()),
            get_boxes_by_storage_use_case: GetBoxesByStorageUseCase::new(box_repository.clone()),
            get_box_by_id_use_case: GetStorageBoxByIdUseCase::new(box_repository.clone()),
            update_box_use_case: UpdateStorageBoxUseCase::new(box_repository.clone()),
            delete_box_use_case: DeleteStorageBoxUseCase::new(box_repository.clone()),
            search_boxes_use_case: SearchStorageBoxesUseCase::new(box_repository),
        }
    }
    
    /// Создает новую коробку
    pub async fn create_box(&self, request: CreateStorageBoxRequest) -> DatabaseResult<StorageBoxResponse> {
        let storage_id = uuid::Uuid::parse_str(&request.storage_id)
            .map_err(|e| DatabaseError::uuid_error(format!("Invalid storage UUID: {}", e)))?;
        
        let storage_box = self.create_box_use_case
            .execute(storage_id, request.name, request.description, request.image_path, request.max_capacity)
            .await?;
        
        Ok(StorageBoxResponse::from(storage_box))
    }
    
    /// Получает список коробок для определенного хранилища
    pub async fn get_boxes_by_storage(&self, storage_id: String) -> DatabaseResult<StorageBoxListResponse> {
        let uuid = uuid::Uuid::parse_str(&storage_id)
            .map_err(|e| DatabaseError::uuid_error(format!("Invalid UUID: {}", e)))?;
        
        let boxes = self.get_boxes_by_storage_use_case
            .execute(uuid)
            .await?;
        
        let box_responses: Vec<StorageBoxResponse> = boxes
            .into_iter()
            .map(StorageBoxResponse::from)
            .collect();
        
        let total_count = box_responses.len() as u64;
        
        Ok(StorageBoxListResponse {
            boxes: box_responses,
            storage_id,
            total_count,
        })
    }
    
    /// Получает коробку по ID
    pub async fn get_box_by_id(&self, id: String) -> DatabaseResult<Option<StorageBoxResponse>> {
        let uuid = uuid::Uuid::parse_str(&id)
            .map_err(|e| DatabaseError::uuid_error(format!("Invalid UUID: {}", e)))?;
        
        let storage_box = self.get_box_by_id_use_case
            .execute(uuid)
            .await?;
        
        Ok(storage_box.map(StorageBoxResponse::from))
    }
    
    /// Обновляет коробку
    pub async fn update_box(&self, request: UpdateStorageBoxRequest) -> DatabaseResult<StorageBoxResponse> {
        let id = uuid::Uuid::parse_str(&request.id)
            .map_err(|e| DatabaseError::uuid_error(format!("Invalid UUID: {}", e)))?;
        
        // Сначала получаем существующую коробку
        let mut storage_box = self.get_box_by_id_use_case
            .execute(id)
            .await?
            .ok_or_else(|| DatabaseError::not_found("StorageBox", request.id.clone()))?;
        
        // Обновляем поля
        storage_box.update_name(request.name)?;
        storage_box.update_description(request.description)?;
        
        if let Some(image_path) = request.image_path {
            storage_box.update_image(Some(image_path));
        }
        
        if let Some(max_capacity) = request.max_capacity {
            storage_box.set_max_capacity(Some(max_capacity));
        }
        
        // Сохраняем изменения
        let updated_box = self.update_box_use_case
            .execute(storage_box)
            .await?;
        
        Ok(StorageBoxResponse::from(updated_box))
    }
    
    /// Удаляет коробку
    pub async fn delete_box(&self, id: String) -> DatabaseResult<bool> {
        let uuid = uuid::Uuid::parse_str(&id)
            .map_err(|e| DatabaseError::uuid_error(format!("Invalid UUID: {}", e)))?;
        
        self.delete_box_use_case.execute(uuid).await
    }
    
    /// Ищет коробки по названию
    pub async fn search_boxes(&self, request: SearchBoxRequest) -> DatabaseResult<SearchBoxResponse> {
        let storage_id = if let Some(storage_id_str) = &request.storage_id {
            Some(uuid::Uuid::parse_str(storage_id_str)
                .map_err(|e| DatabaseError::uuid_error(format!("Invalid storage UUID: {}", e)))?)
        } else {
            None
        };
        
        let boxes = self.search_boxes_use_case
            .execute(storage_id, request.query.clone())
            .await?;
        
        let box_responses: Vec<StorageBoxResponse> = boxes
            .into_iter()
            .map(StorageBoxResponse::from)
            .collect();
        
        let total_found = box_responses.len() as u64;
        
        Ok(SearchBoxResponse {
            query: request.query,
            storage_id: request.storage_id,
            results: box_responses,
            total_found,
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::Arc;
    use tempfile::NamedTempFile;
    use crate::infrastructure::database::{DatabaseManager, DatabaseConfig};
    use crate::infrastructure::repositories::SqliteStorageRepository;

    async fn setup_test_service() -> StorageService {
        let temp_file = NamedTempFile::new().unwrap();
        let database_url = format!("sqlite:{}", temp_file.path().to_str().unwrap());
        
        let config = DatabaseConfig::new(database_url);
        let manager = DatabaseManager::new(config).await.unwrap();
        
        // Вместо миграций создаем таблицу вручную (как в repository тестах)
        let pool = manager.pool();
        
        let create_table_result = sqlx::query(
            r#"
            CREATE TABLE IF NOT EXISTS storages (
                id TEXT PRIMARY KEY NOT NULL,
                name TEXT NOT NULL CHECK(length(name) >= 1 AND length(name) <= 100),
                description TEXT CHECK(length(description) <= 500),
                created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                boxes_count INTEGER NOT NULL DEFAULT 0 CHECK(boxes_count >= 0),
                total_items_count INTEGER NOT NULL DEFAULT 0 CHECK(total_items_count >= 0),
                fill_percentage REAL NOT NULL DEFAULT 0.0 CHECK(fill_percentage >= 0.0 AND fill_percentage <= 100.0)
            )
            "#
        )
        .execute(pool)
        .await;
        
        if let Err(e) = create_table_result {
            panic!("Не удалось создать таблицу storages: {}", e);
        }
        
        // Проверяем, что таблица была создана
        let table_check = sqlx::query(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='storages'"
        )
        .fetch_optional(pool)
        .await;
        
        if let Ok(Some(_)) = table_check {
            println!("✅ Таблица storages успешно создана для сервис тестов");
        } else {
            panic!("Таблица storages не была создана или не найдена");
        }
        
        let repository = Arc::new(SqliteStorageRepository::new(manager.pool().clone()));
        StorageService::new(repository)
    }

    #[tokio::test]
    async fn test_create_storage_success() {
        let service = setup_test_service().await;
        
        let request = CreateStorageRequest {
            name: "Тестовое хранилище".to_string(),
            description: Some("Описание для тестирования".to_string()),
        };
        
        let result = service.create_storage(request).await;
        
        if result.is_err() {
            println!("❌ Ошибка создания хранилища: {:?}", result.as_ref().err());
        }
        
        assert!(result.is_ok());
        let storage_response = result.unwrap();
        
        assert_eq!(storage_response.name, "Тестовое хранилище");
        assert_eq!(storage_response.description, Some("Описание для тестирования".to_string()));
        assert_eq!(storage_response.boxes_count, 0);
        assert_eq!(storage_response.total_items_count, 0);
        assert_eq!(storage_response.fill_percentage, 0.0);
        assert!(!storage_response.id.is_empty());
        
        println!("✅ Хранилище успешно создано с ID: {}", storage_response.id);
    }

    #[tokio::test]
    async fn test_create_storage_validation_errors() {
        let service = setup_test_service().await;
        
        // Тест с пустым названием
        let request = CreateStorageRequest {
            name: "".to_string(),
            description: None,
        };
        
        let result = service.create_storage(request).await;
        assert!(result.is_err());
        
        // Тест со слишком длинным названием
        let long_name = "а".repeat(101);
        let request = CreateStorageRequest {
            name: long_name,
            description: None,
        };
        
        let result = service.create_storage(request).await;
        assert!(result.is_err());
        
        println!("✅ Валидация названий работает корректно");
    }

    #[tokio::test]
    async fn test_storage_list_and_stats() {
        let service = setup_test_service().await;
        
        // Создаем несколько хранилищ
        let requests = vec![
            CreateStorageRequest {
                name: "Гараж".to_string(),
                description: Some("Основной гараж".to_string()),
            },
            CreateStorageRequest {
                name: "Квартира".to_string(),
                description: None,
            },
            CreateStorageRequest {
                name: "Дача".to_string(),
                description: Some("Летний дом".to_string()),
            },
        ];
        
        for request in requests {
            service.create_storage(request).await.unwrap();
        }
        
        // Проверяем список хранилищ
        let list_result = service.get_storage_list(Some(0), Some(10)).await;
        assert!(list_result.is_ok());
        
        let storage_list = list_result.unwrap();
        assert_eq!(storage_list.storages.len(), 3);
        assert_eq!(storage_list.total_count, 3);
        
        println!("✅ Создано {} хранилищ", storage_list.storages.len());
        
        // Проверяем статистику
        let stats_result = service.get_storage_stats().await;
        assert!(stats_result.is_ok());
        
        let stats = stats_result.unwrap();
        assert_eq!(stats.total_storages, 3);
        assert_eq!(stats.total_boxes, 0);
        assert_eq!(stats.total_items, 0);
        
        println!("✅ Статистика: {} хранилищ", stats.total_storages);
    }

    #[tokio::test]
    async fn test_create_storage_full_flow() {
        // Комплексный тест, проверяющий весь процесс создания хранилища
        let service = setup_test_service().await;
        
        // 1. Создаем хранилище
        let create_request = CreateStorageRequest {
            name: "Полный тест".to_string(),
            description: Some("Комплексный тест создания".to_string()),
        };
        
        let created = service.create_storage(create_request).await.unwrap();
        assert!(!created.id.is_empty());
        
        // 2. Проверяем, что оно появилось в списке
        let list = service.get_storage_list(None, None).await.unwrap();
        assert!(list.storages.iter().any(|s| s.id == created.id));
        
        // 3. Проверяем, что можем получить его по ID
        let found = service.get_storage_by_id(created.id.clone()).await.unwrap();
        assert!(found.is_some());
        
        let found_storage = found.unwrap();
        assert_eq!(found_storage.name, "Полный тест");
        assert_eq!(found_storage.description, Some("Комплексный тест создания".to_string()));
        
        // 4. Проверяем статистику
        let stats = service.get_storage_stats().await.unwrap();
        assert!(stats.total_storages >= 1);
        
        println!("✅ Полный тест создания хранилища прошел успешно");
    }
}