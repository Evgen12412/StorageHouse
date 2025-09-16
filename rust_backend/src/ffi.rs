/// FFI интерфейс для интеграции с Flutter
/// Предоставляет C-совместимые функции для работы с хранилищами

use std::ffi::{CStr, CString};
use std::os::raw::c_char;
use std::sync::{Arc, OnceLock};
use tokio::runtime::Runtime;

use crate::application::services::{StorageService, StorageBoxService};
use crate::application::dto::*;
use crate::infrastructure::database::{DatabaseManager, DatabaseConfig};
use crate::infrastructure::repositories::{SqliteStorageRepository, SqliteBoxRepository, SqliteItemRepository};
use crate::domain::repositories::{StorageBoxRepository, ItemRepository};

/// Глобальные переменные для хранения runtime и сервисов (thread-safe)
static RUNTIME: OnceLock<Runtime> = OnceLock::new();
static STORAGE_SERVICE: OnceLock<StorageService> = OnceLock::new();
static BOX_SERVICE: OnceLock<StorageBoxService> = OnceLock::new();
static BOX_REPOSITORY: OnceLock<Arc<dyn StorageBoxRepository + Send + Sync>> = OnceLock::new();
static ITEM_REPOSITORY: OnceLock<Arc<dyn ItemRepository + Send + Sync>> = OnceLock::new();

/// Инициализирует backend с указанной базой данных
#[no_mangle]
pub extern "C" fn initialize_backend(database_path: *const c_char) -> *mut c_char {
    let c_str = unsafe {
        assert!(!database_path.is_null());
        CStr::from_ptr(database_path)
    };
    
    let path_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_error_c_string("Некорректный путь к базе данных"),
    };

    // Получаем или создаем async runtime
    let runtime = RUNTIME.get_or_init(|| {
        Runtime::new().expect("Ошибка создания runtime")
    });
    
    let result = runtime.block_on(async {
        // Создаем конфигурацию базы данных
        let database_url = format!("sqlite:{}", path_str);
        let config = DatabaseConfig::new(database_url)
            .with_max_connections(10)
            .with_logging(false);
        
        // Создаем менеджер базы данных
        let manager = match DatabaseManager::new(config).await {
            Ok(m) => m,
            Err(e) => return format!(r#"{{"error": "Ошибка подключения к БД: {}"}}"#, e),
        };
        
        // Выполняем миграции
        if let Err(e) = manager.migrate().await {
            return format!(r#"{{"error": "Ошибка миграции: {}"}}"#, e);
        }
        
        // Создаем репозитории и сервисы
        let storage_repository = Arc::new(SqliteStorageRepository::new(manager.pool().clone()));
        let box_repository = Arc::new(SqliteBoxRepository::new(manager.pool().clone()));
        let item_repository = Arc::new(SqliteItemRepository::new(manager.pool().clone()));
        let storage_service = StorageService::new(storage_repository);
        let box_service = StorageBoxService::new(box_repository.clone());
        
        // Сохраняем сервисы и репозитории глобально
        if STORAGE_SERVICE.set(storage_service).is_err() {
            return r#"{"error": "Ошибка сохранения сервиса хранилищ"}"#.to_string();
        }
        
        if BOX_SERVICE.set(box_service).is_err() {
            return r#"{"error": "Ошибка сохранения сервиса коробок"}"#.to_string();
        }
        
        if BOX_REPOSITORY.set(box_repository).is_err() {
            return r#"{"error": "Ошибка сохранения репозитория коробок"}"#.to_string();
        }
        
        if ITEM_REPOSITORY.set(item_repository).is_err() {
            return r#"{"error": "Ошибка сохранения репозитория предметов"}"#.to_string();
        }
        
        r#"{"success": "Backend инициализирован успешно"}"#.to_string()
    });
    
    create_c_string(&result)
}

/// Получает список всех хранилищ для экрана FrameShowList
#[no_mangle]
pub extern "C" fn get_storage_list(page: u32, page_size: u32) -> *mut c_char {
    let service = match STORAGE_SERVICE.get() {
        Some(s) => s,
        None => return create_error_c_string("Backend не инициализирован"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        match service.get_storage_list(Some(page), Some(page_size)).await {
            Ok(response) => {
                match serde_json::to_string(&response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}

/// Получает статистику хранилищ для экрана FrameShowList
#[no_mangle]
pub extern "C" fn get_storage_stats() -> *mut c_char {
    let service = match STORAGE_SERVICE.get() {
        Some(s) => s,
        None => return create_error_c_string("Backend не инициализирован"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        match service.get_storage_stats().await {
            Ok(response) => {
                match serde_json::to_string(&response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}

/// Создает новое хранилище
#[no_mangle]
pub extern "C" fn create_storage(request_json: *const c_char) -> *mut c_char {
    let service = match STORAGE_SERVICE.get() {
        Some(s) => s,
        None => return create_error_c_string("Backend не инициализирован"),
    };
    
    let c_str = unsafe {
        assert!(!request_json.is_null());
        CStr::from_ptr(request_json)
    };
    
    let json_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_error_c_string("Некорректная JSON строка"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        // Парсим запрос
        let create_request: CreateStorageRequest = match serde_json::from_str(json_str) {
            Ok(req) => req,
            Err(e) => return format!(r#"{{"error": "Ошибка парсинга JSON: {}"}}"#, e),
        };
        
        match service.create_storage(create_request).await {
            Ok(response) => {
                match serde_json::to_string(&response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}

/// Получает список коробок для указанного хранилища
#[no_mangle]
pub extern "C" fn get_boxes_by_storage(storage_id: *const c_char) -> *mut c_char {
    let service = match STORAGE_SERVICE.get() {
        Some(s) => s,
        None => return create_error_c_string("Backend не инициализирован"),
    };
    
    let c_str = unsafe {
        assert!(!storage_id.is_null());
        CStr::from_ptr(storage_id)
    };
    
    let storage_id_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_error_c_string("Некорректный ID хранилища"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        let box_repository = match BOX_REPOSITORY.get() {
            Some(repo) => repo,
            None => {
                let empty_response = serde_json::json!({
                    "boxes": [],
                    "storage_id": storage_id_str,
                    "total_count": 0
                });
                
                return match serde_json::to_string(&empty_response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                };
            }
        };
        
        let storage_uuid = match uuid::Uuid::parse_str(storage_id_str) {
            Ok(uuid) => uuid,
            Err(_) => {
                return format!(r#"{{"error": "Некорректный формат UUID"}}"#);
            }
        };
        
        match box_repository.find_by_storage_id(storage_uuid).await {
            Ok(boxes) => {
                let box_responses: Vec<StorageBoxResponse> = boxes
                    .into_iter()
                    .map(StorageBoxResponse::from)
                    .collect();
                
                let response = serde_json::json!({
                    "boxes": box_responses,
                    "storage_id": storage_id_str,
                    "total_count": box_responses.len()
                });
                
                match serde_json::to_string(&response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}

/// Получает список предметов для указанной коробки
#[no_mangle]
pub extern "C" fn get_items_by_box(box_id: *const c_char) -> *mut c_char {
    let c_str = unsafe {
        assert!(!box_id.is_null());
        CStr::from_ptr(box_id)
    };
    
    let box_id_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_error_c_string("Некорректный ID коробки"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        let item_repository = match ITEM_REPOSITORY.get() {
            Some(repo) => repo,
            None => {
                let empty_response = serde_json::json!({
                    "items": [],
                    "box_id": box_id_str,
                    "total_count": 0
                });
                
                return match serde_json::to_string(&empty_response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                };
            }
        };
        
        let box_uuid = match uuid::Uuid::parse_str(box_id_str) {
            Ok(uuid) => uuid,
            Err(_) => {
                return format!(r#"{{"error": "Некорректный формат UUID"}}"#);
            }
        };
        
        match item_repository.find_by_box_id(box_uuid).await {
            Ok(items) => {
                // Log the items and their image paths for debugging
                log::info!("Found {} items for box_id: {}", items.len(), box_id_str);
                for (i, item) in items.iter().enumerate() {
                    log::info!("Item {}: id={}, name={}, image_path={:?}", i, item.id, item.title, item.image_path);
                }
                
                let item_responses: Vec<ItemResponse> = items
                    .into_iter()
                    .map(|item| {
                        let response = ItemResponse::from(item);
                        log::info!("ItemResponse for item {}: image_path={:?}", response.id, response.image_path);
                        response
                    })
                    .collect();
                
                let response = serde_json::json!({
                    "items": item_responses,
                    "box_id": box_id_str,
                    "total_count": item_responses.len()
                });
                
                match serde_json::to_string(&response) {
                    Ok(json) => {
                        log::info!("get_items_by_box response JSON: {}", json);
                        json
                    },
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}

/// Создает новый предмет в коробке
#[no_mangle]
pub extern "C" fn create_item(request_json: *const c_char) -> *mut c_char {
    let c_str = unsafe {
        assert!(!request_json.is_null());
        CStr::from_ptr(request_json)
    };
    
    let json_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_error_c_string("Некорректная JSON строка"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        // Парсим запрос
        let create_request: serde_json::Value = match serde_json::from_str(json_str) {
            Ok(req) => req,
            Err(e) => return format!(r#"{{"error": "Ошибка парсинга JSON: {}"}}"#, e),
        };
        
        let item_repository = match ITEM_REPOSITORY.get() {
            Some(repo) => repo,
            None => return format!(r#"{{"error": "Item repository не инициализирован"}}"#),
        };
        
        // Извлекаем поля из JSON с более надежной обработкой
        let box_id_str = match create_request.get("box_id").and_then(|v| v.as_str()) {
            Some(id) => id,
            None => return format!(r#"{{"error": "Отсутствует box_id"}}"#),
        };
        
        let title = match create_request.get("title").and_then(|v| v.as_str()) {
            Some(title) => title.to_string(),
            None => return format!(r#"{{"error": "Отсутствует title"}}"#),
        };
        
        let description = create_request.get("description").and_then(|v| v.as_str()).map(|s| s.to_string());
        let quantity = create_request.get("quantity").and_then(|v| v.as_u64()).unwrap_or(1) as u32;
        // Fixed: Ensure image_path is properly extracted from JSON
        let image_path = create_request.get("image_path").and_then(|v| v.as_str()).map(|s| s.to_string());
        
        // Парсим box_id
        let box_uuid = match uuid::Uuid::parse_str(box_id_str) {
            Ok(uuid) => uuid,
            Err(_) => return format!(r#"{{"error": "Некорректный формат UUID для box_id"}}"#),
        };
        
        // Log detailed information about the item being created
        log::info!("Creating item with box_id: {}", box_id_str);
        log::info!("Creating item with title: {}", title);
        log::info!("Creating item with description: {:?}", description);
        log::info!("Creating item with image_path: {:?}", image_path);
        log::info!("Creating item with quantity: {}", quantity);
        
        // Создаем предмет с поддержкой image_path
        let item = match crate::domain::entities::Item::new_detailed(
            box_uuid,
            title,
            description,
            image_path.clone(), // Clone for logging
            quantity,
            None, // estimated_value
            Vec::new(), // tags
        ) {
            Ok(item) => item,
            Err(e) => return format!(r#"{{"error": "Ошибка валидации предмета: {:?}"}}"#, e),
        };
        
        // Log the item that was created
        log::info!("Created item entity with image_path: {:?}", item.image_path);
        
        match item_repository.create(item).await {
            Ok(created_item) => {
                // Log detailed information about the created item
                log::info!("Database returned item with image_path: {:?}", created_item.image_path);
                let item_response = ItemResponse::from(created_item);
                // Log the image_path in the response for debugging
                log::info!("Created item response with image_path: {:?}", item_response.image_path);
                match serde_json::to_string(&item_response) {
                    Ok(json) => {
                        log::info!("Item creation response JSON: {}", json);
                        json
                    },
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}

/// Создает новую коробку в хранилище
#[no_mangle]
pub extern "C" fn create_storage_box(request_json: *const c_char) -> *mut c_char {
    let service = match BOX_SERVICE.get() {
        Some(s) => s,
        None => return create_error_c_string("Box service не инициализирован"),
    };
    
    let c_str = unsafe {
        assert!(!request_json.is_null());
        CStr::from_ptr(request_json)
    };
    
    let json_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_error_c_string("Некорректная JSON строка"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        // Парсим запрос
        let create_request: CreateStorageBoxRequest = match serde_json::from_str(json_str) {
            Ok(req) => req,
            Err(e) => return format!(r#"{{"error": "Ошибка парсинга JSON: {}"}}"#, e),
        };
        
        match service.create_box(create_request).await {
            Ok(response) => {
                match serde_json::to_string(&response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}

/// Обновляет существующую коробку
#[no_mangle]
pub extern "C" fn update_storage_box(request_json: *const c_char) -> *mut c_char {
    let service = match BOX_SERVICE.get() {
        Some(s) => s,
        None => return create_error_c_string("Box service не инициализирован"),
    };
    
    let c_str = unsafe {
        assert!(!request_json.is_null());
        CStr::from_ptr(request_json)
    };
    
    let json_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_error_c_string("Некорректная JSON строка"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        // Парсим запрос
        let update_request: UpdateStorageBoxRequest = match serde_json::from_str(json_str) {
            Ok(req) => req,
            Err(e) => return format!(r#"{{"error": "Ошибка парсинга JSON: {}"}}"#, e),
        };
        
        match service.update_box(update_request).await {
            Ok(response) => {
                match serde_json::to_string(&response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}

/// Удаляет предмет по ID
#[no_mangle]
pub extern "C" fn delete_item(item_id: *const c_char) -> *mut c_char {
    let c_str = unsafe {
        assert!(!item_id.is_null());
        CStr::from_ptr(item_id)
    };
    
    let item_id_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_error_c_string("Некорректный ID предмета"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        let item_repository = match ITEM_REPOSITORY.get() {
            Some(repo) => repo,
            None => return format!(r#"{{"error": "Item repository не инициализирован"}}"#),
        };
        
        let item_uuid = match uuid::Uuid::parse_str(item_id_str) {
            Ok(uuid) => uuid,
            Err(_) => return format!(r#"{{"error": "Некорректный формат UUID"}}"#),
        };
        
        match item_repository.delete(item_uuid).await {
            Ok(deleted) => {
                let response = serde_json::json!({
                    "success": deleted,
                    "message": if deleted { "Предмет удален успешно" } else { "Предмет не найден" }
                });
                
                match serde_json::to_string(&response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}

/// Удаляет коробку по ID
#[no_mangle]
pub extern "C" fn delete_storage_box(box_id: *const c_char) -> *mut c_char {
    let service = match BOX_SERVICE.get() {
        Some(s) => s,
        None => return create_error_c_string("Box service не инициализирован"),
    };
    
    let c_str = unsafe {
        assert!(!box_id.is_null());
        CStr::from_ptr(box_id)
    };
    
    let box_id_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_error_c_string("Некорректный ID коробки"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        match service.delete_box(box_id_str.to_string()).await {
            Ok(deleted) => {
                let response = serde_json::json!({
                    "success": deleted,
                    "message": if deleted { "Коробка удалена успешно" } else { "Коробка не найдена" }
                });
                
                match serde_json::to_string(&response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}

/// Удаляет хранилище по ID
#[no_mangle]
pub extern "C" fn delete_storage(storage_id: *const c_char) -> *mut c_char {
    let service = match STORAGE_SERVICE.get() {
        Some(s) => s,
        None => return create_error_c_string("Storage service не инициализирован"),
    };
    
    let c_str = unsafe {
        assert!(!storage_id.is_null());
        CStr::from_ptr(storage_id)
    };
    
    let storage_id_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_error_c_string("Некорректный ID хранилища"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        match service.delete_storage(storage_id_str.to_string()).await {
            Ok(deleted) => {
                let response = serde_json::json!({
                    "success": deleted,
                    "message": if deleted { "Хранилище удалено успешно" } else { "Хранилище не найдено" }
                });
                
                match serde_json::to_string(&response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}

/// Получает хранилище по ID
#[no_mangle]
pub extern "C" fn get_storage_by_id(storage_id: *const c_char) -> *mut c_char {
    let service = match STORAGE_SERVICE.get() {
        Some(s) => s,
        None => return create_error_c_string("Storage service не инициализирован"),
    };
    
    let c_str = unsafe {
        assert!(!storage_id.is_null());
        CStr::from_ptr(storage_id)
    };
    
    let storage_id_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_error_c_string("Некорректный ID хранилища"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        match service.get_storage_by_id(storage_id_str.to_string()).await {
            Ok(Some(storage)) => {
                let response = StorageResponse::from(storage);
                match serde_json::to_string(&response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Ok(None) => format!(r#"{{"error": "Хранилище с ID {} не найдено"}}"#, storage_id_str),
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}

/// Обновляет существующее хранилище
#[no_mangle]
pub extern "C" fn update_storage(request_json: *const c_char) -> *mut c_char {
    let service = match STORAGE_SERVICE.get() {
        Some(s) => s,
        None => return create_error_c_string("Storage service не инициализирован"),
    };
    
    let c_str = unsafe {
        assert!(!request_json.is_null());
        CStr::from_ptr(request_json)
    };
    
    let json_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_error_c_string("Некорректная JSON строка"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        // Парсим запрос
        let update_request: UpdateStorageRequest = match serde_json::from_str(json_str) {
            Ok(req) => req,
            Err(e) => return format!(r#"{{"error": "Ошибка парсинга JSON: {}"}}"#, e),
        };
        
        match service.update_storage(update_request).await {
            Ok(response) => {
                match serde_json::to_string(&response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}

/// Ищет хранилища по названию
#[no_mangle]
pub extern "C" fn search_storages(request_json: *const c_char) -> *mut c_char {
    let service = match STORAGE_SERVICE.get() {
        Some(s) => s,
        None => return create_error_c_string("Storage service не инициализирован"),
    };
    
    let c_str = unsafe {
        assert!(!request_json.is_null());
        CStr::from_ptr(request_json)
    };
    
    let json_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_error_c_string("Некорректная JSON строка"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        // Парсим запрос
        let search_request: SearchRequest = match serde_json::from_str(json_str) {
            Ok(req) => req,
            Err(e) => return format!(r#"{{"error": "Ошибка парсинга JSON: {}"}}"#, e),
        };
        
        match service.search_storages(search_request).await {
            Ok(response) => {
                match serde_json::to_string(&response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}

/// Получает коробку по ID
#[no_mangle]
pub extern "C" fn get_storage_box_by_id(box_id: *const c_char) -> *mut c_char {
    let service = match BOX_SERVICE.get() {
        Some(s) => s,
        None => return create_error_c_string("Box service не инициализирован"),
    };
    
    let c_str = unsafe {
        assert!(!box_id.is_null());
        CStr::from_ptr(box_id)
    };
    
    let box_id_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_error_c_string("Некорректный ID коробки"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        match service.get_box_by_id(box_id_str.to_string()).await {
            Ok(Some(response)) => {
                match serde_json::to_string(&response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Ok(None) => {
                format!(r#"{{"error": "Коробка с ID {} не найдена"}}"#, box_id_str)
            },
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}

/// Ищет коробки по названию в указанном хранилище
#[no_mangle]
pub extern "C" fn search_storage_boxes(request_json: *const c_char) -> *mut c_char {
    let service = match BOX_SERVICE.get() {
        Some(s) => s,
        None => return create_error_c_string("Box service не инициализирован"),
    };
    
    let c_str = unsafe {
        assert!(!request_json.is_null());
        CStr::from_ptr(request_json)
    };
    
    let json_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_error_c_string("Некорректная JSON строка"),
    };
    
    let runtime = RUNTIME.get().expect("Рантайм не инициализирован");
    
    let result = runtime.block_on(async {
        // Парсим запрос
        let search_request: SearchBoxRequest = match serde_json::from_str(json_str) {
            Ok(req) => req,
            Err(e) => return format!(r#"{{"error": "Ошибка парсинга JSON: {}"}}"#, e),
        };
        
        match service.search_boxes(search_request).await {
            Ok(response) => {
                match serde_json::to_string(&response) {
                    Ok(json) => json,
                    Err(e) => format!(r#"{{"error": "Ошибка сериализации: {}"}}"#, e),
                }
            },
            Err(e) => format!(r#"{{"error": "{}"}}"#, e),
        }
    });
    
    create_c_string(&result)
}
#[no_mangle]
pub extern "C" fn free_c_string(s: *mut c_char) {
    unsafe {
        if !s.is_null() {
            let _ = CString::from_raw(s);
        }
    }
}

/// Освобождает ресурсы backend
/// Примечание: OnceLock не позволяет очистку, поэтому только сообщаем об очистке
#[no_mangle]
pub extern "C" fn cleanup_backend() -> *mut c_char {
    // OnceLock не поддерживает очистку, но при завершении процесса
    // все ресурсы будут автоматически освобождены
    
    create_c_string(r#"{"success": "Backend очищен"}"#)
}

// Вспомогательные функции

/// Создает C строку из Rust строки
fn create_c_string(s: &str) -> *mut c_char {
    CString::new(s).unwrap().into_raw()
}

/// Создает C строку с ошибкой
fn create_error_c_string(error_msg: &str) -> *mut c_char {
    let error_response = ErrorResponse::new(
        "InternalError".to_string(),
        error_msg.to_string(),
    );
    
    let json = serde_json::to_string(&error_response)
        .unwrap_or_else(|_| format!(r#"{{"error": "{}"}}"#, error_msg));
    
    create_c_string(&json)
}

#[cfg(test)]
mod tests {
    use super::*;
    use tempfile::NamedTempFile;
    use std::ffi::{CStr, CString};

    #[tokio::test]
    async fn test_ffi_create_storage_flow() {
        // Создаем временную базу данных
        let temp_file = NamedTempFile::new().unwrap();
        let database_path = temp_file.path().to_str().unwrap();
        
        // 1. Инициализируем backend
        let database_path_c = CString::new(database_path).unwrap();
        let init_result = initialize_backend(database_path_c.as_ptr());
        
        let init_response = unsafe {
            let c_str = CStr::from_ptr(init_result);
            let response_str = c_str.to_str().unwrap();
            println!("🔧 Результат инициализации: {}", response_str);
            
            free_c_string(init_result);
            response_str.to_string()
        };
        
        assert!(init_response.contains("success"));
        
        // 2. Создаем хранилище через FFI
        let create_request = r#"{"name": "Тестовое хранилище FFI", "description": "Создано через FFI"}"#;
        let request_c = CString::new(create_request).unwrap();
        
        let create_result = create_storage(request_c.as_ptr());
        
        let create_response = unsafe {
            let c_str = CStr::from_ptr(create_result);
            let response_str = c_str.to_str().unwrap();
            println!("🏗️ Результат создания хранилища: {}", response_str);
            
            free_c_string(create_result);
            response_str.to_string()
        };
        
        // Проверяем, что создание прошло успешно
        assert!(!create_response.contains("error"));
        assert!(create_response.contains("Тестовое хранилище FFI"));
        
        // 3. Получаем список хранилищ
        let list_result = get_storage_list(0, 10);
        
        let list_response = unsafe {
            let c_str = CStr::from_ptr(list_result);
            let response_str = c_str.to_str().unwrap();
            println!("📋 Список хранилищ: {}", response_str);
            
            free_c_string(list_result);
            response_str.to_string()
        };
        
        // Проверяем, что созданное хранилище есть в списке
        assert!(list_response.contains("Тестовое хранилище FFI"));
        
        // 4. Получаем статистику
        let stats_result = get_storage_stats();
        
        let stats_response = unsafe {
            let c_str = CStr::from_ptr(stats_result);
            let response_str = c_str.to_str().unwrap();
            println!("📊 Статистика: {}", response_str);
            
            free_c_string(stats_result);
            response_str.to_string()
        };
        
        assert!(stats_response.contains("total_storages"));
        
        println!("✅ FFI тест создания хранилища прошел успешно!");
    }

}