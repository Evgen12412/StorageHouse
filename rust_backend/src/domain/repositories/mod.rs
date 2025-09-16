/// Трейты репозиториев для абстракции доступа к данным
/// Определяют контракты для работы с хранилищами данных
/// Реализуют принципы чистой архитектуры, где доменный слой не зависит от инфраструктуры

use async_trait::async_trait;
use uuid::Uuid;
use crate::domain::entities::{Storage, StorageBox, Item};
use crate::infrastructure::errors::DatabaseError;

/// Результат операции с базой данных
pub type DatabaseResult<T> = Result<T, DatabaseError>;

/// Трейт репозитория для работы с хранилищами
/// Определяет все операции CRUD для сущности Storage
#[async_trait]
pub trait StorageRepository: Send + Sync {
    /// Создает новое хранилище в базе данных
    /// 
    /// # Аргументы
    /// * `storage` - Сущность хранилища для создания
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Storage>` - Созданное хранилище с обновленными полями или ошибка
    async fn create(&self, storage: Storage) -> DatabaseResult<Storage>;
    
    /// Находит хранилище по его уникальному идентификатору
    /// 
    /// # Аргументы
    /// * `id` - Уникальный идентификатор хранилища
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Option<Storage>>` - Найденное хранилище или None, если не найдено
    async fn find_by_id(&self, id: Uuid) -> DatabaseResult<Option<Storage>>;
    
    /// Обновляет существующее хранилище
    /// 
    /// # Аргументы
    /// * `storage` - Обновленная сущность хранилища
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Storage>` - Обновленное хранилище или ошибка
    async fn update(&self, storage: Storage) -> DatabaseResult<Storage>;
    
    /// Удаляет хранилище по идентификатору
    /// 
    /// # Аргументы
    /// * `id` - Уникальный идентификатор хранилища для удаления
    /// 
    /// # Возвращает
    /// * `DatabaseResult<bool>` - true, если хранилище было удалено, false если не найдено
    async fn delete(&self, id: Uuid) -> DatabaseResult<bool>;
    
    /// Получает все хранилища с пагинацией
    /// 
    /// # Аргументы
    /// * `limit` - Максимальное количество записей для возврата
    /// * `offset` - Смещение от начала результатов
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Vec<Storage>>` - Список хранилищ или ошибка
    async fn find_all(&self, limit: Option<u32>, offset: Option<u32>) -> DatabaseResult<Vec<Storage>>;
    
    /// Ищет хранилища по названию (поиск по подстроке, нечувствителен к регистру)
    /// 
    /// # Аргументы
    /// * `name_pattern` - Паттерн для поиска в названии
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Vec<Storage>>` - Список найденных хранилищ
    async fn find_by_name_pattern(&self, name_pattern: &str) -> DatabaseResult<Vec<Storage>>;
    
    /// Получает общее количество хранилищ
    /// 
    /// # Возвращает
    /// * `DatabaseResult<u64>` - Общее количество хранилищ в базе данных
    async fn count(&self) -> DatabaseResult<u64>;
    
    /// Получает хранилища, отсортированные по дате создания
    /// 
    /// # Аргументы
    /// * `ascending` - true для сортировки по возрастанию, false по убыванию
    /// * `limit` - Максимальное количество записей
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Vec<Storage>>` - Отсортированный список хранилищ
    async fn find_all_ordered_by_created(&self, ascending: bool, limit: Option<u32>) -> DatabaseResult<Vec<Storage>>;
}

/// Трейт репозитория для работы с коробками хранения
/// Определяет все операции CRUD для сущности StorageBox
#[async_trait]
pub trait StorageBoxRepository: Send + Sync {
    /// Создает новую коробку в базе данных
    /// 
    /// # Аргументы
    /// * `storage_box` - Сущность коробки для создания
    /// 
    /// # Возвращает
    /// * `DatabaseResult<StorageBox>` - Созданная коробка или ошибка
    async fn create(&self, storage_box: StorageBox) -> DatabaseResult<StorageBox>;
    
    /// Находит коробку по её уникальному идентификатору
    /// 
    /// # Аргументы
    /// * `id` - Уникальный идентификатор коробки
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Option<StorageBox>>` - Найденная коробка или None
    async fn find_by_id(&self, id: Uuid) -> DatabaseResult<Option<StorageBox>>;
    
    /// Обновляет существующую коробку
    /// 
    /// # Аргументы
    /// * `storage_box` - Обновленная сущность коробки
    /// 
    /// # Возвращает
    /// * `DatabaseResult<StorageBox>` - Обновленная коробка или ошибка
    async fn update(&self, storage_box: StorageBox) -> DatabaseResult<StorageBox>;
    
    /// Удаляет коробку по идентификатору
    /// 
    /// # Аргументы
    /// * `id` - Уникальный идентификатор коробки для удаления
    /// 
    /// # Возвращает
    /// * `DatabaseResult<bool>` - true, если коробка была удалена
    async fn delete(&self, id: Uuid) -> DatabaseResult<bool>;
    
    /// Получает все коробки, принадлежащие определенному хранилищу
    /// 
    /// # Аргументы
    /// * `storage_id` - Идентификатор родительского хранилища
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Vec<StorageBox>>` - Список коробок в хранилище
    async fn find_by_storage_id(&self, storage_id: Uuid) -> DatabaseResult<Vec<StorageBox>>;
    
    /// Ищет коробки по названию (поиск по подстроке)
    /// 
    /// # Аргументы
    /// * `storage_id` - Идентификатор хранилища для ограничения поиска
    /// * `name_pattern` - Паттерн для поиска в названии
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Vec<StorageBox>>` - Список найденных коробок
    async fn find_by_name_pattern(&self, storage_id: Option<Uuid>, name_pattern: &str) -> DatabaseResult<Vec<StorageBox>>;
    
    /// Получает коробки с определенным статусом
    /// 
    /// # Аргументы
    /// * `storage_id` - Идентификатор хранилища (опционально)
    /// * `status` - Статус коробок для поиска
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Vec<StorageBox>>` - Список коробок с указанным статусом
    async fn find_by_status(&self, storage_id: Option<Uuid>, status: &str) -> DatabaseResult<Vec<StorageBox>>;
    
    /// Получает общее количество коробок
    /// 
    /// # Аргументы
    /// * `storage_id` - Идентификатор хранилища для ограничения подсчета (опционально)
    /// 
    /// # Возвращает
    /// * `DatabaseResult<u64>` - Количество коробок
    async fn count(&self, storage_id: Option<Uuid>) -> DatabaseResult<u64>;
}

/// Трейт репозитория для работы с предметами
/// Определяет все операции CRUD для сущности Item
#[async_trait]
pub trait ItemRepository: Send + Sync {
    /// Создает новый предмет в базе данных
    /// 
    /// # Аргументы
    /// * `item` - Сущность предмета для создания
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Item>` - Созданный предмет или ошибка
    async fn create(&self, item: Item) -> DatabaseResult<Item>;
    
    /// Находит предмет по его уникальному идентификатору
    /// 
    /// # Аргументы
    /// * `id` - Уникальный идентификатор предмета
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Option<Item>>` - Найденный предмет или None
    async fn find_by_id(&self, id: Uuid) -> DatabaseResult<Option<Item>>;
    
    /// Обновляет существующий предмет
    /// 
    /// # Аргументы
    /// * `item` - Обновленная сущность предмета
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Item>` - Обновленный предмет или ошибка
    async fn update(&self, item: Item) -> DatabaseResult<Item>;
    
    /// Удаляет предмет по идентификатору
    /// 
    /// # Аргументы
    /// * `id` - Уникальный идентификатор предмета для удаления
    /// 
    /// # Возвращает
    /// * `DatabaseResult<bool>` - true, если предмет был удален
    async fn delete(&self, id: Uuid) -> DatabaseResult<bool>;
    
    /// Получает все предметы, находящиеся в определенной коробке
    /// 
    /// # Аргументы
    /// * `box_id` - Идентификатор коробки
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Vec<Item>>` - Список предметов в коробке
    async fn find_by_box_id(&self, box_id: Uuid) -> DatabaseResult<Vec<Item>>;
    
    /// Ищет предметы по названию (поиск по подстроке)
    /// 
    /// # Аргументы
    /// * `title_pattern` - Паттерн для поиска в названии
    /// * `box_id` - Идентификатор коробки для ограничения поиска (опционально)
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Vec<Item>>` - Список найденных предметов
    async fn find_by_title_pattern(&self, title_pattern: &str, box_id: Option<Uuid>) -> DatabaseResult<Vec<Item>>;
    
    /// Ищет предметы по тегам
    /// 
    /// # Аргументы
    /// * `tag_names` - Список названий тегов
    /// * `match_all` - true если нужно найти предметы со всеми тегами, false для любого тега
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Vec<Item>>` - Список предметов с указанными тегами
    async fn find_by_tags(&self, tag_names: &[String], match_all: bool) -> DatabaseResult<Vec<Item>>;
    
    /// Получает предметы с истекающим сроком годности
    /// 
    /// # Аргументы
    /// * `days_ahead` - Количество дней вперед для проверки срока годности
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Vec<Item>>` - Список предметов с истекающим сроком
    async fn find_expiring_soon(&self, days_ahead: u32) -> DatabaseResult<Vec<Item>>;
    
    /// Получает общее количество предметов
    /// 
    /// # Аргументы
    /// * `box_id` - Идентификатор коробки для ограничения подсчета (опционально)
    /// 
    /// # Возвращает
    /// * `DatabaseResult<u64>` - Количество предметов
    async fn count(&self, box_id: Option<Uuid>) -> DatabaseResult<u64>;
    
    /// Перемещает предмет в другую коробку
    /// 
    /// # Аргументы
    /// * `item_id` - Идентификатор предмета
    /// * `new_box_id` - Идентификатор новой коробки
    /// 
    /// # Возвращает
    /// * `DatabaseResult<bool>` - true, если предмет был перемещен
    async fn move_to_box(&self, item_id: Uuid, new_box_id: Uuid) -> DatabaseResult<bool>;
}

/// Дополнительные методы для работы с тегами
#[async_trait]
pub trait TagRepository: Send + Sync {
    /// Создает новый тег
    /// 
    /// # Аргументы
    /// * `name` - Название тега
    /// * `description` - Описание тега (опционально)
    /// * `color` - Цвет тега в HEX формате (опционально)
    /// 
    /// # Возвращает
    /// * `DatabaseResult<u32>` - ID созданного тега
    async fn create_tag(&self, name: String, description: Option<String>, color: Option<String>) -> DatabaseResult<u32>;
    
    /// Получает все теги
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Vec<(u32, String, Option<String>, Option<String>, u32)>>` - Список тегов (id, name, description, color, usage_count)
    async fn get_all_tags(&self) -> DatabaseResult<Vec<(u32, String, Option<String>, Option<String>, u32)>>;
    
    /// Добавляет тег к предмету
    /// 
    /// # Аргументы
    /// * `item_id` - Идентификатор предмета
    /// * `tag_id` - Идентификатор тега
    /// 
    /// # Возвращает
    /// * `DatabaseResult<bool>` - true, если тег был добавлен
    async fn add_tag_to_item(&self, item_id: Uuid, tag_id: u32) -> DatabaseResult<bool>;
    
    /// Удаляет тег у предмета
    /// 
    /// # Аргументы
    /// * `item_id` - Идентификатор предмета
    /// * `tag_id` - Идентификатор тега
    /// 
    /// # Возвращает
    /// * `DatabaseResult<bool>` - true, если тег был удален
    async fn remove_tag_from_item(&self, item_id: Uuid, tag_id: u32) -> DatabaseResult<bool>;
    
    /// Получает теги предмета
    /// 
    /// # Аргументы
    /// * `item_id` - Идентификатор предмета
    /// 
    /// # Возвращает
    /// * `DatabaseResult<Vec<String>>` - Список названий тегов
    async fn get_item_tags(&self, item_id: Uuid) -> DatabaseResult<Vec<String>>;
}