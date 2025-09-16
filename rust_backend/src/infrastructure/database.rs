/// Модуль для работы с базой данных
/// Содержит настройку подключения, пула соединений и миграций

use sqlx::{SqlitePool, sqlite::SqliteConnectOptions, ConnectOptions, Row};
use std::str::FromStr;
use log::LevelFilter;
use crate::infrastructure::errors::{DatabaseError, DatabaseResult};

/// Конфигурация базы данных
#[derive(Debug, Clone)]
pub struct DatabaseConfig {
    /// Путь к файлу базы данных SQLite
    pub database_url: String,
    /// Максимальное количество соединений в пуле
    pub max_connections: u32,
    /// Минимальное количество соединений в пуле
    pub min_connections: u32,
    /// Включить логирование SQL запросов
    pub enable_logging: bool,
}

impl Default for DatabaseConfig {
    fn default() -> Self {
        Self {
            database_url: "sqlite:kladovka.db".to_string(),
            max_connections: 10,
            min_connections: 2,
            enable_logging: false,
        }
    }
}

impl DatabaseConfig {
    /// Создает новую конфигурацию с указанным путем к базе данных
    pub fn new(database_url: String) -> Self {
        Self {
            database_url,
            ..Default::default()
        }
    }
    
    /// Устанавливает максимальное количество соединений
    pub fn with_max_connections(mut self, max_connections: u32) -> Self {
        self.max_connections = max_connections;
        self
    }
    
    /// Устанавливает минимальное количество соединений
    pub fn with_min_connections(mut self, min_connections: u32) -> Self {
        self.min_connections = min_connections;
        self
    }
    
    /// Включает логирование SQL запросов
    pub fn with_logging(mut self, enable_logging: bool) -> Self {
        self.enable_logging = enable_logging;
        self
    }
}

/// Менеджер базы данных
/// Отвечает за создание соединений, выполнение миграций и управление пулом
pub struct DatabaseManager {
    pool: SqlitePool,
    config: DatabaseConfig,
}

impl DatabaseManager {
    /// Создает новый менеджер базы данных с указанной конфигурацией
    /// 
    /// # Аргументы
    /// * `config` - Конфигурация базы данных
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Self>` - Менеджер базы данных или ошибка
    pub async fn new(config: DatabaseConfig) -> DatabaseResult<Self> {
        // Настраиваем опции подключения к SQLite
        let mut connect_options = SqliteConnectOptions::from_str(&config.database_url)
            .map_err(|e| DatabaseError::config_error(format!("Неверный URL базы данных: {}", e)))?
            .create_if_missing(true)
            .journal_mode(sqlx::sqlite::SqliteJournalMode::Wal)
            .synchronous(sqlx::sqlite::SqliteSynchronous::Normal)
            .busy_timeout(std::time::Duration::from_secs(30));
        
        // Настраиваем логирование
        if config.enable_logging {
            connect_options = connect_options.log_statements(LevelFilter::Debug);
        }
        
        // Создаем пул соединений
        let pool = SqlitePool::connect_with(connect_options)
            .await
            .map_err(|e| DatabaseError::connection_error(format!("Не удалось подключиться к базе данных: {}", e)))?;
        
        // Устанавливаем параметры пула
        pool.set_connect_options(
            SqliteConnectOptions::from_str(&config.database_url)?
                .create_if_missing(true)
        );
        
        log::info!("Успешно подключились к базе данных: {}", config.database_url);
        
        Ok(Self { pool, config })
    }
    
    /// Возвращает пул соединений
    pub fn pool(&self) -> &SqlitePool {
        &self.pool
    }
    
    /// Возвращает конфигурацию
    pub fn config(&self) -> &DatabaseConfig {
        &self.config
    }
    
    /// Выполняет миграции базы данных
    /// 
    /// # Возвращает
    /// * `DatabaseResult<()>` - Успех или ошибка миграции
    pub async fn migrate(&self) -> DatabaseResult<()> {
        log::info!("Начинаем миграцию базы данных...");
        
        sqlx::migrate!("./migrations")
            .run(&self.pool)
            .await
            .map_err(|e| DatabaseError::migration_error(format!("Ошибка выполнения миграций: {}", e)))?;
        
        log::info!("Миграция базы данных завершена успешно");
        Ok(())
    }
    
    /// Проверяет состояние подключения к базе данных
    /// 
    /// # Возвращает
    /// * `DatabaseResult<bool>` - true, если подключение активно
    pub async fn health_check(&self) -> DatabaseResult<bool> {
        let result = sqlx::query("SELECT 1 as health_check")
            .fetch_one(&self.pool)
            .await
            .map_err(DatabaseError::from)?;
        
        let health_value: i32 = result.get("health_check");
        Ok(health_value == 1)
    }
    
    /// Получает информацию о базе данных
    /// 
    /// # Возвращает
    /// * `DatabaseResult<DatabaseInfo>` - Информация о базе данных
    pub async fn get_database_info(&self) -> DatabaseResult<DatabaseInfo> {
        // Получаем версию SQLite
        let version_result = sqlx::query("SELECT sqlite_version() as version")
            .fetch_one(&self.pool)
            .await
            .map_err(DatabaseError::from)?;
        
        let sqlite_version: String = version_result.get("version");
        
        // Получаем размер базы данных
        let size_result = sqlx::query("PRAGMA page_count; PRAGMA page_size;")
            .fetch_all(&self.pool)
            .await
            .map_err(DatabaseError::from)?;
        
        let page_count: i32 = if size_result.len() >= 1 { 
            size_result[0].get(0) 
        } else { 
            0 
        };
        
        let page_size: i32 = if size_result.len() >= 2 { 
            size_result[1].get(0) 
        } else { 
            4096 
        };
        
        let database_size = (page_count as u64) * (page_size as u64);
        
        // Получаем количество таблиц
        let tables_result = sqlx::query(
            "SELECT COUNT(*) as table_count FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'"
        )
        .fetch_one(&self.pool)
        .await
        .map_err(DatabaseError::from)?;
        
        let table_count: i32 = tables_result.get("table_count");
        
        Ok(DatabaseInfo {
            sqlite_version,
            database_size,
            table_count: table_count as u32,
            database_path: self.config.database_url.clone(),
            pool_size: self.pool.size(),
            idle_connections: self.pool.num_idle() as u32,
        })
    }
    
    /// Закрывает все соединения в пуле
    pub async fn close(&self) {
        self.pool.close().await;
        log::info!("Соединения с базой данных закрыты");
    }
    
    /// Выполняет операцию в транзакции
    /// 
    /// # Аргументы
    /// * `operation` - Асинхронная функция для выполнения в транзакции
    /// 
    /// # Возвращает
    /// * `DatabaseResult<T>` - Результат операции
    pub async fn with_transaction<T, F, Fut>(&self, operation: F) -> DatabaseResult<T>
    where
        F: for<'tx> FnOnce(sqlx::Transaction<'tx, sqlx::Sqlite>) -> Fut,
        Fut: std::future::Future<Output = DatabaseResult<T>>,
    {
        let tx = self.pool
            .begin()
            .await
            .map_err(|e| DatabaseError::transaction_error(format!("Не удалось начать транзакцию: {}", e)))?;
        
        match operation(tx).await {
            Ok(result) => {
                // Транзакция автоматически зафиксируется при выходе из области видимости
                Ok(result)
            },
            Err(e) => {
                // Транзакция автоматически откатится при выходе из области видимости
                Err(e)
            }
        }
    }
}

/// Информация о базе данных
#[derive(Debug, Clone)]
pub struct DatabaseInfo {
    /// Версия SQLite
    pub sqlite_version: String,
    /// Размер базы данных в байтах
    pub database_size: u64,
    /// Количество таблиц
    pub table_count: u32,
    /// Путь к файлу базы данных
    pub database_path: String,
    /// Текущий размер пула соединений
    pub pool_size: u32,
    /// Количество свободных соединений
    pub idle_connections: u32,
}

impl DatabaseInfo {
    /// Возвращает размер базы данных в мегабайтах
    pub fn size_mb(&self) -> f64 {
        self.database_size as f64 / 1024.0 / 1024.0
    }
    
    /// Возвращает процент активных соединений
    pub fn active_connections_percent(&self) -> f64 {
        if self.pool_size == 0 {
            0.0
        } else {
            ((self.pool_size - self.idle_connections) as f64 / self.pool_size as f64) * 100.0
        }
    }
}

/// Вспомогательные функции для работы с базой данных
pub mod utils {
    use super::*;
    use uuid::Uuid;
    use chrono::{DateTime, Utc};
    
    /// Преобразует строку в UUID с обработкой ошибок
    pub fn parse_uuid(uuid_str: &str) -> DatabaseResult<Uuid> {
        Uuid::parse_str(uuid_str)
            .map_err(|e| DatabaseError::uuid_error(format!("Неверный формат UUID '{}': {}", uuid_str, e)))
    }
    
    /// Преобразует опциональную строку в опциональный UUID
    pub fn parse_optional_uuid(uuid_str: Option<&str>) -> DatabaseResult<Option<Uuid>> {
        match uuid_str {
            Some(s) => Ok(Some(parse_uuid(s)?)),
            None => Ok(None),
        }
    }
    
    /// Форматирует UUID в строку для SQLite
    pub fn format_uuid(uuid: &Uuid) -> String {
        uuid.to_string()
    }
    
    /// Форматирует опциональный UUID в опциональную строку
    pub fn format_optional_uuid(uuid: &Option<Uuid>) -> Option<String> {
        uuid.as_ref().map(|u| format_uuid(u))
    }
    
    /// Парсит дату и время из строки (поддерживает RFC3339 и SQLite формат)
    pub fn parse_datetime(datetime_str: &str) -> DatabaseResult<DateTime<Utc>> {
        // Сначала пробуем RFC3339 формат
        if let Ok(dt) = DateTime::parse_from_rfc3339(datetime_str) {
            return Ok(dt.with_timezone(&Utc));
        }
        
        // Затем пробуем SQLite формат
        chrono::NaiveDateTime::parse_from_str(datetime_str, "%Y-%m-%d %H:%M:%S")
            .map(|dt| dt.and_utc())
            .map_err(|e| DatabaseError::query_error(format!("Неверный формат даты '{}': {}", datetime_str, e)))
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use tempfile::NamedTempFile;
    use uuid::Uuid;

    #[tokio::test]
    async fn test_database_manager_creation() {
        let temp_file = NamedTempFile::new().unwrap();
        let database_url = format!("sqlite:{}", temp_file.path().to_str().unwrap());
        
        let config = DatabaseConfig::new(database_url)
            .with_max_connections(5)
            .with_logging(true);
        
        let manager = DatabaseManager::new(config).await;
        assert!(manager.is_ok());
        
        let manager = manager.unwrap();
        assert_eq!(manager.config().max_connections, 5);
        assert!(manager.config().enable_logging);
    }

    #[tokio::test]
    async fn test_health_check() {
        let temp_file = NamedTempFile::new().unwrap();
        let database_url = format!("sqlite:{}", temp_file.path().to_str().unwrap());
        
        let config = DatabaseConfig::new(database_url);
        let manager = DatabaseManager::new(config).await.unwrap();
        
        let health = manager.health_check().await;
        assert!(health.is_ok());
        assert!(health.unwrap());
    }

    #[test]
    fn test_uuid_utils() {
        use utils::*;
        
        let uuid = Uuid::new_v4();
        let uuid_str = format_uuid(&uuid);
        
        let parsed_uuid = parse_uuid(&uuid_str).unwrap();
        assert_eq!(uuid, parsed_uuid);
        
        let invalid_uuid = parse_uuid("invalid-uuid");
        assert!(invalid_uuid.is_err());
    }
}