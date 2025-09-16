/// Use cases для работы с хранилищами и коробками
/// Реализуют бизнес-логику приложения, независимую от инфраструктуры

use std::sync::Arc;
use uuid::Uuid;
use validator::Validate;
use crate::domain::entities::{Storage, StorageBox};
use crate::domain::repositories::{StorageRepository, StorageBoxRepository, DatabaseResult};

/// Сценарий создания нового хранилища
pub struct CreateStorageUseCase {
    storage_repository: Arc<dyn StorageRepository>,
}

impl CreateStorageUseCase {
    pub fn new(storage_repository: Arc<dyn StorageRepository>) -> Self {
        Self { storage_repository }
    }
    
    /// Создает новое хранилище
    pub async fn execute(&self, name: String, description: Option<String>) -> DatabaseResult<Storage> {
        // Валидация и создание доменной сущности
        let storage = Storage::new(name, description)
            .map_err(|e| crate::infrastructure::errors::DatabaseError::validation_error("storage", format!("{:?}", e)))?;
        
        // Сохранение через репозиторий
        self.storage_repository.create(storage).await
    }
}

/// Сценарий получения всех хранилищ для экрана FrameShowList
pub struct GetStorageListUseCase {
    storage_repository: Arc<dyn StorageRepository>,
}

impl GetStorageListUseCase {
    pub fn new(storage_repository: Arc<dyn StorageRepository>) -> Self {
        Self { storage_repository }
    }
    
    /// Получает список всех хранилищ с пагинацией
    pub async fn execute(&self, limit: Option<u32>, offset: Option<u32>) -> DatabaseResult<Vec<Storage>> {
        self.storage_repository.find_all(limit, offset).await
    }
}

/// Сценарий получения хранилища по ID
pub struct GetStorageByIdUseCase {
    storage_repository: Arc<dyn StorageRepository>,
}

impl GetStorageByIdUseCase {
    pub fn new(storage_repository: Arc<dyn StorageRepository>) -> Self {
        Self { storage_repository }
    }
    
    /// Получает хранилище по его ID
    pub async fn execute(&self, id: Uuid) -> DatabaseResult<Option<Storage>> {
        self.storage_repository.find_by_id(id).await
    }
}

/// Сценарий обновления хранилища
pub struct UpdateStorageUseCase {
    storage_repository: Arc<dyn StorageRepository>,
}

impl UpdateStorageUseCase {
    pub fn new(storage_repository: Arc<dyn StorageRepository>) -> Self {
        Self { storage_repository }
    }
    
    /// Обновляет существующее хранилище
    pub async fn execute(&self, storage: Storage) -> DatabaseResult<Storage> {
        // Дополнительная валидация если нужна
        storage.validate()
            .map_err(|e| crate::infrastructure::errors::DatabaseError::validation_error("storage", format!("{:?}", e)))?;
        
        self.storage_repository.update(storage).await
    }
}

/// Сценарий удаления хранилища
pub struct DeleteStorageUseCase {
    storage_repository: Arc<dyn StorageRepository>,
}

impl DeleteStorageUseCase {
    pub fn new(storage_repository: Arc<dyn StorageRepository>) -> Self {
        Self { storage_repository }
    }
    
    /// Удаляет хранилище по ID
    pub async fn execute(&self, id: Uuid) -> DatabaseResult<bool> {
        self.storage_repository.delete(id).await
    }
}

/// Сценарий поиска хранилищ по названию
pub struct SearchStoragesUseCase {
    storage_repository: Arc<dyn StorageRepository>,
}

impl SearchStoragesUseCase {
    pub fn new(storage_repository: Arc<dyn StorageRepository>) -> Self {
        Self { storage_repository }
    }
    
    /// Ищет хранилища по части названия
    pub async fn execute(&self, search_query: String) -> DatabaseResult<Vec<Storage>> {
        if search_query.trim().is_empty() {
            return Ok(Vec::new());
        }
        
        self.storage_repository.find_by_name_pattern(&search_query).await
    }
}

// =====================================================
// Storage Box Use Cases
// =====================================================

/// Сценарий создания новой коробки
pub struct CreateStorageBoxUseCase {
    box_repository: Arc<dyn StorageBoxRepository>,
}

impl CreateStorageBoxUseCase {
    pub fn new(box_repository: Arc<dyn StorageBoxRepository>) -> Self {
        Self { box_repository }
    }
    
    /// Создает новую коробку в хранилище
    pub async fn execute(
        &self, 
        storage_id: Uuid, 
        name: String, 
        description: Option<String>,
        image_path: Option<String>,
        max_capacity: Option<u32>
    ) -> DatabaseResult<StorageBox> {
        // Валидация и создание доменной сущности
        let storage_box = StorageBox::new(storage_id, name, description, image_path, max_capacity)
            .map_err(|e| crate::infrastructure::errors::DatabaseError::validation_error("storage_box", format!("{:?}", e)))?;
        
        // Сохранение через репозиторий
        self.box_repository.create(storage_box).await
    }
}

/// Сценарий получения коробок хранилища
pub struct GetBoxesByStorageUseCase {
    box_repository: Arc<dyn StorageBoxRepository>,
}

impl GetBoxesByStorageUseCase {
    pub fn new(box_repository: Arc<dyn StorageBoxRepository>) -> Self {
        Self { box_repository }
    }
    
    /// Получает все коробки для определенного хранилища
    pub async fn execute(&self, storage_id: Uuid) -> DatabaseResult<Vec<StorageBox>> {
        self.box_repository.find_by_storage_id(storage_id).await
    }
}

/// Сценарий получения коробки по ID
pub struct GetStorageBoxByIdUseCase {
    box_repository: Arc<dyn StorageBoxRepository>,
}

impl GetStorageBoxByIdUseCase {
    pub fn new(box_repository: Arc<dyn StorageBoxRepository>) -> Self {
        Self { box_repository }
    }
    
    /// Получает коробку по её ID
    pub async fn execute(&self, id: Uuid) -> DatabaseResult<Option<StorageBox>> {
        self.box_repository.find_by_id(id).await
    }
}

/// Сценарий обновления коробки
pub struct UpdateStorageBoxUseCase {
    box_repository: Arc<dyn StorageBoxRepository>,
}

impl UpdateStorageBoxUseCase {
    pub fn new(box_repository: Arc<dyn StorageBoxRepository>) -> Self {
        Self { box_repository }
    }
    
    /// Обновляет существующую коробку
    pub async fn execute(&self, storage_box: StorageBox) -> DatabaseResult<StorageBox> {
        // Дополнительная валидация если нужна
        storage_box.validate()
            .map_err(|e| crate::infrastructure::errors::DatabaseError::validation_error("storage_box", format!("{:?}", e)))?;
        
        self.box_repository.update(storage_box).await
    }
}

/// Сценарий удаления коробки
pub struct DeleteStorageBoxUseCase {
    box_repository: Arc<dyn StorageBoxRepository>,
}

impl DeleteStorageBoxUseCase {
    pub fn new(box_repository: Arc<dyn StorageBoxRepository>) -> Self {
        Self { box_repository }
    }
    
    /// Удаляет коробку по ID
    pub async fn execute(&self, id: Uuid) -> DatabaseResult<bool> {
        self.box_repository.delete(id).await
    }
}

/// Сценарий поиска коробок по названию
pub struct SearchStorageBoxesUseCase {
    box_repository: Arc<dyn StorageBoxRepository>,
}

impl SearchStorageBoxesUseCase {
    pub fn new(box_repository: Arc<dyn StorageBoxRepository>) -> Self {
        Self { box_repository }
    }
    
    /// Ищет коробки по части названия в определенном хранилище
    pub async fn execute(&self, storage_id: Option<Uuid>, search_query: String) -> DatabaseResult<Vec<StorageBox>> {
        if search_query.trim().is_empty() {
            return Ok(Vec::new());
        }
        
        self.box_repository.find_by_name_pattern(storage_id, &search_query).await
    }
}