/// Модуль содержит доменные сущности - основные бизнес-объекты приложения
/// Это чистые структуры данных без зависимостей от внешних компонентов

pub mod storage;
pub mod storage_box;
pub mod item;

// Переэкспорт основных сущностей для удобства использования
pub use storage::Storage;
pub use storage_box::StorageBox;
pub use item::Item;