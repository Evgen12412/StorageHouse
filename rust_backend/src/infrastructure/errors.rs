/// Модуль для обработки ошибок инфраструктурного слоя
/// Определяет специфичные типы ошибок для работы с базой данных и внешними сервисами

use thiserror::Error;

/// Результат операции с базой данных
pub type DatabaseResult<T> = Result<T, DatabaseError>;

/// Основной тип ошибок для работы с базой данных
#[derive(Error, Debug)]
pub enum DatabaseError {
    /// Ошибка подключения к базе данных
    #[error("Ошибка подключения к базе данных: {message}")]
    ConnectionError { message: String },
    
    /// Ошибка выполнения SQL запроса
    #[error("Ошибка выполнения запроса: {message}")]
    QueryError { message: String },
    
    /// Ошибка валидации данных
    #[error("Ошибка валидации: {field}: {message}")]
    ValidationError { field: String, message: String },
    
    /// Запись не найдена
    #[error("Запись не найдена: {entity_type} с ID {id}")]
    NotFound { entity_type: String, id: String },
    
    /// Нарушение уникальности
    #[error("Нарушение уникальности: {constraint}")]
    UniqueViolation { constraint: String },
    
    /// Нарушение внешнего ключа
    #[error("Нарушение внешнего ключа: {constraint}")]
    ForeignKeyViolation { constraint: String },
    
    /// Ошибка транзакции
    #[error("Ошибка транзакции: {message}")]
    TransactionError { message: String },
    
    /// Ошибка миграции базы данных
    #[error("Ошибка миграции: {message}")]
    MigrationError { message: String },
    
    /// Ошибка сериализации/десериализации JSON
    #[error("Ошибка JSON: {message}")]
    JsonError { message: String },
    
    /// Ошибка работы с UUID
    #[error("Ошибка UUID: {message}")]
    UuidError { message: String },
    
    /// Внутренняя ошибка базы данных
    #[error("Внутренняя ошибка базы данных: {message}")]
    InternalError { message: String },
    
    /// Ошибка конфигурации
    #[error("Ошибка конфигурации: {message}")]
    ConfigError { message: String },
}

impl DatabaseError {
    /// Создает ошибку подключения
    pub fn connection_error(message: impl Into<String>) -> Self {
        Self::ConnectionError { message: message.into() }
    }
    
    /// Создает ошибку запроса
    pub fn query_error(message: impl Into<String>) -> Self {
        Self::QueryError { message: message.into() }
    }
    
    /// Создает ошибку валидации
    pub fn validation_error(field: impl Into<String>, message: impl Into<String>) -> Self {
        Self::ValidationError { 
            field: field.into(), 
            message: message.into() 
        }
    }
    
    /// Создает ошибку "не найдено"
    pub fn not_found(entity_type: impl Into<String>, id: impl Into<String>) -> Self {
        Self::NotFound { 
            entity_type: entity_type.into(), 
            id: id.into() 
        }
    }
    
    /// Создает ошибку уникальности
    pub fn unique_violation(constraint: impl Into<String>) -> Self {
        Self::UniqueViolation { constraint: constraint.into() }
    }
    
    /// Создает ошибку внешнего ключа
    pub fn foreign_key_violation(constraint: impl Into<String>) -> Self {
        Self::ForeignKeyViolation { constraint: constraint.into() }
    }
    
    /// Создает ошибку транзакции
    pub fn transaction_error(message: impl Into<String>) -> Self {
        Self::TransactionError { message: message.into() }
    }
    
    /// Создает ошибку миграции
    pub fn migration_error(message: impl Into<String>) -> Self {
        Self::MigrationError { message: message.into() }
    }
    
    /// Создает ошибку JSON
    pub fn json_error(message: impl Into<String>) -> Self {
        Self::JsonError { message: message.into() }
    }
    
    /// Создает ошибку UUID
    pub fn uuid_error(message: impl Into<String>) -> Self {
        Self::UuidError { message: message.into() }
    }
    
    /// Создает внутреннюю ошибку
    pub fn internal_error(message: impl Into<String>) -> Self {
        Self::InternalError { message: message.into() }
    }
    
    /// Создает ошибку конфигурации
    pub fn config_error(message: impl Into<String>) -> Self {
        Self::ConfigError { message: message.into() }
    }
    
    /// Проверяет, является ли ошибка ошибкой "не найдено"
    pub fn is_not_found(&self) -> bool {
        matches!(self, DatabaseError::NotFound { .. })
    }
    
    /// Проверяет, является ли ошибка ошибкой валидации
    pub fn is_validation_error(&self) -> bool {
        matches!(self, DatabaseError::ValidationError { .. })
    }
    
    /// Проверяет, является ли ошибка ошибкой уникальности
    pub fn is_unique_violation(&self) -> bool {
        matches!(self, DatabaseError::UniqueViolation { .. })
    }
}

/// Преобразование ошибок SQLx в DatabaseError
impl From<sqlx::Error> for DatabaseError {
    fn from(err: sqlx::Error) -> Self {
        match err {
            sqlx::Error::Database(db_err) => {
                let code = db_err.code().unwrap_or_default();
                let message = db_err.message();
                
                // Анализируем код ошибки SQLite
                if code == "19" || code == "2067" { // SQLITE_CONSTRAINT
                    if message.contains("UNIQUE") {
                        DatabaseError::unique_violation(message)
                    } else if message.contains("FOREIGN KEY") {
                        DatabaseError::foreign_key_violation(message)
                    } else {
                        DatabaseError::query_error(format!("Нарушение ограничения: {}", message))
                    }
                } else {
                    DatabaseError::query_error(format!("Ошибка базы данных: {}", message))
                }
            },
            sqlx::Error::RowNotFound => {
                DatabaseError::not_found("Record", "unknown")
            },
            sqlx::Error::ColumnNotFound(column) => {
                DatabaseError::query_error(format!("Столбец не найден: {}", column))
            },
            sqlx::Error::ColumnIndexOutOfBounds { index, len } => {
                DatabaseError::query_error(format!("Индекс столбца {} вне границ (всего столбцов: {})", index, len))
            },
            sqlx::Error::ColumnDecode { index, source } => {
                DatabaseError::query_error(format!("Ошибка декодирования столбца {}: {}", index, source))
            },
            sqlx::Error::PoolClosed => {
                DatabaseError::connection_error("Пул соединений закрыт")
            },
            sqlx::Error::PoolTimedOut => {
                DatabaseError::connection_error("Тайм-аут пула соединений")
            },
            sqlx::Error::Migrate(migrate_err) => {
                DatabaseError::migration_error(format!("Ошибка миграции: {}", migrate_err))
            },
            _ => {
                DatabaseError::internal_error(format!("Неизвестная ошибка SQLx: {}", err))
            }
        }
    }
}

/// Преобразование ошибок UUID в DatabaseError
impl From<uuid::Error> for DatabaseError {
    fn from(err: uuid::Error) -> Self {
        DatabaseError::uuid_error(format!("Ошибка UUID: {}", err))
    }
}

/// Преобразование ошибок JSON в DatabaseError
impl From<serde_json::Error> for DatabaseError {
    fn from(err: serde_json::Error) -> Self {
        DatabaseError::json_error(format!("Ошибка JSON: {}", err))
    }
}

/// Преобразование ошибок валидации в DatabaseError
impl From<validator::ValidationErrors> for DatabaseError {
    fn from(err: validator::ValidationErrors) -> Self {
        let mut error_messages = Vec::new();
        
        for (field, field_errors) in err.field_errors() {
            for error in field_errors {
                let message = error.message
                    .as_ref()
                    .map(|m| m.to_string())
                    .unwrap_or_else(|| "Ошибка валидации".to_string());
                error_messages.push(format!("{}: {}", field, message));
            }
        }
        
        DatabaseError::validation_error(
            "multiple_fields",
            error_messages.join("; ")
        )
    }
}

/// Расширение для Result для удобной работы с ошибками
pub trait DatabaseResultExt<T> {
    /// Преобразует ошибку "не найдено" в None
    fn not_found_to_none(self) -> Result<Option<T>, DatabaseError>;
    
    /// Добавляет контекст к ошибке
    fn with_context(self, context: &str) -> Result<T, DatabaseError>;
}

impl<T> DatabaseResultExt<T> for Result<T, DatabaseError> {
    fn not_found_to_none(self) -> Result<Option<T>, DatabaseError> {
        match self {
            Ok(value) => Ok(Some(value)),
            Err(err) if err.is_not_found() => Ok(None),
            Err(err) => Err(err),
        }
    }
    
    fn with_context(self, context: &str) -> Result<T, DatabaseError> {
        self.map_err(|err| {
            DatabaseError::internal_error(format!("{}: {}", context, err))
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_database_error_creation() {
        let err = DatabaseError::connection_error("Test connection error");
        assert!(matches!(err, DatabaseError::ConnectionError { .. }));
        assert_eq!(err.to_string(), "Ошибка подключения к базе данных: Test connection error");
    }

    #[test]
    fn test_database_error_checks() {
        let not_found_err = DatabaseError::not_found("User", "123");
        assert!(not_found_err.is_not_found());
        assert!(!not_found_err.is_validation_error());
        
        let validation_err = DatabaseError::validation_error("name", "required");
        assert!(!validation_err.is_not_found());
        assert!(validation_err.is_validation_error());
    }

    #[test]
    fn test_result_extension() {
        let ok_result: Result<String, DatabaseError> = Ok("test".to_string());
        let option_result = ok_result.not_found_to_none();
        assert_eq!(option_result.unwrap(), Some("test".to_string()));
        
        let not_found_result: Result<String, DatabaseError> = Err(DatabaseError::not_found("Test", "123"));
        let option_result = not_found_result.not_found_to_none();
        assert_eq!(option_result.unwrap(), None);
    }
}