/// Библиотека kladovka_backend
/// Реализует чистую архитектуру для управления хранилищами, коробками и предметами
/// Используется как FFI библиотека для интеграции с Flutter приложением

// Модули чистой архитектуры
pub mod domain;
pub mod infrastructure;
pub mod application;

// FFI интерфейс для Flutter
pub mod ffi;

// Старые модули для совместимости (будут удалены после миграции)
mod legacy;

// Переэкспорт для совместимости
pub use legacy::*;

// Переэкспорт основных компонентов новой архитектуры
pub use domain::{Storage, StorageBox, Item};
pub use application::services::StorageService;
pub use infrastructure::database::{DatabaseManager, DatabaseConfig};
pub use infrastructure::repositories::SqliteStorageRepository;