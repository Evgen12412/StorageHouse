/// SQLite implementation of StorageBoxRepository
/// Handles all database operations for storage boxes

use async_trait::async_trait;
use sqlx::{Row, SqlitePool};
use uuid::Uuid;

use crate::domain::entities::StorageBox;
use crate::domain::repositories::{StorageBoxRepository, DatabaseResult};
use crate::infrastructure::errors::DatabaseError;
use crate::infrastructure::database::utils;

/// SQLite repository implementation for storage boxes
pub struct SqliteBoxRepository {
    pool: SqlitePool,
}

impl SqliteBoxRepository {
    /// Creates a new SqliteBoxRepository instance
    pub fn new(pool: SqlitePool) -> Self {
        Self { pool }
    }
    
    /// Converts a database row to a StorageBox entity
    fn row_to_storage_box(row: &sqlx::sqlite::SqliteRow) -> DatabaseResult<StorageBox> {
        let id_str: String = row.try_get("id").map_err(DatabaseError::from)?;
        let storage_id_str: String = row.try_get("storage_id").map_err(DatabaseError::from)?;
        let name: String = row.try_get("name").map_err(DatabaseError::from)?;
        let description: Option<String> = row.try_get("description").map_err(DatabaseError::from)?;
        let image_path: Option<String> = row.try_get("image_path").map_err(DatabaseError::from)?;
        let status_str: String = row.try_get("status").map_err(DatabaseError::from)?;
        let created_at_str: String = row.try_get("created_at").map_err(DatabaseError::from)?;
        let updated_at_str: String = row.try_get("updated_at").map_err(DatabaseError::from)?;
        let items_count: i32 = row.try_get("items_count").unwrap_or(0);
        let max_capacity: Option<i32> = row.try_get("max_capacity").map_err(DatabaseError::from)?;
        
        let id = utils::parse_uuid(&id_str)?;
        let storage_id = utils::parse_uuid(&storage_id_str)?;
        let status = match status_str.as_str() {
            "Empty" => crate::domain::entities::storage_box::BoxStatus::Empty,
            "PartiallyFilled" => crate::domain::entities::storage_box::BoxStatus::PartiallyFilled,
            "Full" => crate::domain::entities::storage_box::BoxStatus::Full,
            _ => crate::domain::entities::storage_box::BoxStatus::Empty,
        };
        
        let created_at = utils::parse_datetime(&created_at_str)?;
        let updated_at = utils::parse_datetime(&updated_at_str)?;
        
        Ok(StorageBox {
            id,
            storage_id,
            name,
            description,
            image_path,
            status,
            created_at,
            updated_at,
            items_count: items_count as u32,
            max_capacity: max_capacity.map(|c| c as u32),
        })
    }
}

#[async_trait]
impl StorageBoxRepository for SqliteBoxRepository {
    /// Creates a new storage box in the database
    async fn create(&self, mut storage_box: StorageBox) -> DatabaseResult<StorageBox> {
        let id_str = utils::format_uuid(&storage_box.id);
        let storage_id_str = utils::format_uuid(&storage_box.storage_id);
        let created_at_str = storage_box.created_at.to_rfc3339();
        let updated_at_str = storage_box.updated_at.to_rfc3339();
        let status_str = match storage_box.status {
            crate::domain::entities::storage_box::BoxStatus::Empty => "Empty",
            crate::domain::entities::storage_box::BoxStatus::PartiallyFilled => "PartiallyFilled",
            crate::domain::entities::storage_box::BoxStatus::Full => "Full",
        };
        
        let result = sqlx::query(
            r#"
            INSERT INTO storage_boxes (id, storage_id, name, description, image_path, status, created_at, updated_at, max_capacity)
            VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9)
            "#
        )
        .bind(&id_str)
        .bind(&storage_id_str)
        .bind(&storage_box.name)
        .bind(&storage_box.description)
        .bind(&storage_box.image_path)
        .bind(status_str)
        .bind(&created_at_str)
        .bind(&updated_at_str)
        .bind(storage_box.max_capacity.map(|c| c as i32))
        .execute(&self.pool)
        .await
        .map_err(DatabaseError::from)?;
        
        if result.rows_affected() == 0 {
            return Err(DatabaseError::query_error("Не удалось создать коробку"));
        }
        
        // Update the items count from database
        let count_row = sqlx::query("SELECT COUNT(*) as count FROM items WHERE box_id = ?1")
            .bind(&id_str)
            .fetch_one(&self.pool)
            .await
            .map_err(DatabaseError::from)?;
        
        let items_count: i32 = count_row.try_get("count").unwrap_or(0);
        storage_box.items_count = items_count as u32;
        
        log::info!("Создана новая коробка с ID: {}", storage_box.id);
        Ok(storage_box)
    }
    
    /// Finds a storage box by its ID
    async fn find_by_id(&self, id: Uuid) -> DatabaseResult<Option<StorageBox>> {
        let id_str = utils::format_uuid(&id);
        
        let row = sqlx::query(
            r#"
            SELECT sb.id, sb.storage_id, sb.name, sb.description, sb.image_path, sb.status, 
                   sb.created_at, sb.updated_at, sb.max_capacity,
                   COALESCE(COUNT(i.id), 0) as items_count
            FROM storage_boxes sb
            LEFT JOIN items i ON sb.id = i.box_id
            WHERE sb.id = ?1
            GROUP BY sb.id
            "#
        )
        .bind(&id_str)
        .fetch_optional(&self.pool)
        .await
        .map_err(DatabaseError::from)?;
        
        match row {
            Some(row) => {
                let storage_box = Self::row_to_storage_box(&row)?;
                Ok(Some(storage_box))
            },
            None => Ok(None)
        }
    }
    
    /// Updates an existing storage box
    async fn update(&self, storage_box: StorageBox) -> DatabaseResult<StorageBox> {
        let id_str = utils::format_uuid(&storage_box.id);
        let updated_at_str = chrono::Utc::now().to_rfc3339();
        let status_str = match storage_box.status {
            crate::domain::entities::storage_box::BoxStatus::Empty => "Empty",
            crate::domain::entities::storage_box::BoxStatus::PartiallyFilled => "PartiallyFilled",
            crate::domain::entities::storage_box::BoxStatus::Full => "Full",
        };
        
        let result = sqlx::query(
            r#"
            UPDATE storage_boxes 
            SET name = ?2, description = ?3, image_path = ?4, status = ?5, updated_at = ?6, max_capacity = ?7
            WHERE id = ?1
            "#
        )
        .bind(&id_str)
        .bind(&storage_box.name)
        .bind(&storage_box.description)
        .bind(&storage_box.image_path)
        .bind(status_str)
        .bind(&updated_at_str)
        .bind(storage_box.max_capacity.map(|c| c as i32))
        .execute(&self.pool)
        .await
        .map_err(DatabaseError::from)?;
        
        if result.rows_affected() == 0 {
            return Err(DatabaseError::not_found("Коробка", &id_str));
        }
        
        // Return the updated box
        self.find_by_id(storage_box.id).await?
            .ok_or_else(|| DatabaseError::not_found("Коробка", "обновленная"))
    }
    
    /// Deletes a storage box by ID
    async fn delete(&self, id: Uuid) -> DatabaseResult<bool> {
        let id_str = utils::format_uuid(&id);
        
        let result = sqlx::query("DELETE FROM storage_boxes WHERE id = ?1")
            .bind(&id_str)
            .execute(&self.pool)
            .await
            .map_err(DatabaseError::from)?;
        
        Ok(result.rows_affected() > 0)
    }
    
    /// Finds all storage boxes for a specific storage
    async fn find_by_storage_id(&self, storage_id: Uuid) -> DatabaseResult<Vec<StorageBox>> {
        let storage_id_str = utils::format_uuid(&storage_id);
        
        let rows = sqlx::query(
            r#"
            SELECT sb.id, sb.storage_id, sb.name, sb.description, sb.image_path, sb.status, 
                   sb.created_at, sb.updated_at, sb.max_capacity,
                   COALESCE(COUNT(i.id), 0) as items_count
            FROM storage_boxes sb
            LEFT JOIN items i ON sb.id = i.box_id
            WHERE sb.storage_id = ?1
            GROUP BY sb.id
            ORDER BY sb.created_at ASC
            "#
        )
        .bind(&storage_id_str)
        .fetch_all(&self.pool)
        .await
        .map_err(DatabaseError::from)?;
        
        let mut boxes = Vec::new();
        for row in rows {
            let storage_box = Self::row_to_storage_box(&row)?;
            boxes.push(storage_box);
        }
        
        Ok(boxes)
    }
    
    /// Finds storage boxes by name pattern
    async fn find_by_name_pattern(&self, storage_id: Option<Uuid>, name_pattern: &str) -> DatabaseResult<Vec<StorageBox>> {
        let pattern = format!("%{}%", name_pattern);
        
        let (query_str, storage_id_param) = if let Some(storage_id) = storage_id {
            (
                r#"
                SELECT sb.id, sb.storage_id, sb.name, sb.description, sb.image_path, sb.status, 
                       sb.created_at, sb.updated_at, sb.max_capacity,
                       COALESCE(COUNT(i.id), 0) as items_count
                FROM storage_boxes sb
                LEFT JOIN items i ON sb.id = i.box_id
                WHERE sb.name LIKE ?1 COLLATE NOCASE AND sb.storage_id = ?2
                GROUP BY sb.id
                ORDER BY sb.name ASC
                "#,
                Some(utils::format_uuid(&storage_id))
            )
        } else {
            (
                r#"
                SELECT sb.id, sb.storage_id, sb.name, sb.description, sb.image_path, sb.status, 
                       sb.created_at, sb.updated_at, sb.max_capacity,
                       COALESCE(COUNT(i.id), 0) as items_count
                FROM storage_boxes sb
                LEFT JOIN items i ON sb.id = i.box_id
                WHERE sb.name LIKE ?1 COLLATE NOCASE
                GROUP BY sb.id
                ORDER BY sb.name ASC
                "#,
                None
            )
        };
        
        let mut query = sqlx::query(query_str).bind(&pattern);
        
        if let Some(storage_id_str) = storage_id_param {
            query = query.bind(storage_id_str);
        }
        
        let rows = query.fetch_all(&self.pool).await.map_err(DatabaseError::from)?;
        
        let mut boxes = Vec::new();
        for row in rows {
            let storage_box = Self::row_to_storage_box(&row)?;
            boxes.push(storage_box);
        }
        
        Ok(boxes)
    }
    
    /// Finds storage boxes by status
    async fn find_by_status(&self, storage_id: Option<Uuid>, status: &str) -> DatabaseResult<Vec<StorageBox>> {
        let (query_str, storage_id_str) = if let Some(storage_id) = storage_id {
            let storage_id_str = utils::format_uuid(&storage_id);
            (
                r#"
                SELECT sb.id, sb.storage_id, sb.name, sb.description, sb.image_path, sb.status, 
                       sb.created_at, sb.updated_at, sb.max_capacity,
                       COALESCE(COUNT(i.id), 0) as items_count
                FROM storage_boxes sb
                LEFT JOIN items i ON sb.id = i.box_id
                WHERE sb.status = ?1 AND sb.storage_id = ?2
                GROUP BY sb.id
                ORDER BY sb.created_at ASC
                "#,
                Some(storage_id_str)
            )
        } else {
            (
                r#"
                SELECT sb.id, sb.storage_id, sb.name, sb.description, sb.image_path, sb.status, 
                       sb.created_at, sb.updated_at, sb.max_capacity,
                       COALESCE(COUNT(i.id), 0) as items_count
                FROM storage_boxes sb
                LEFT JOIN items i ON sb.id = i.box_id
                WHERE sb.status = ?1
                GROUP BY sb.id
                ORDER BY sb.created_at ASC
                "#,
                None
            )
        };
        
        let mut query = sqlx::query(query_str).bind(status);
        
        if let Some(storage_id_str) = storage_id_str {
            query = query.bind(storage_id_str);
        }
        
        let rows = query.fetch_all(&self.pool).await.map_err(DatabaseError::from)?;
        
        let mut boxes = Vec::new();
        for row in rows {
            let storage_box = Self::row_to_storage_box(&row)?;
            boxes.push(storage_box);
        }
        
        Ok(boxes)
    }
    
    /// Gets the total count of storage boxes
    async fn count(&self, storage_id: Option<Uuid>) -> DatabaseResult<u64> {
        let (query_str, storage_id_str) = if let Some(storage_id) = storage_id {
            let storage_id_str = utils::format_uuid(&storage_id);
            ("SELECT COUNT(*) as count FROM storage_boxes WHERE storage_id = ?1", Some(storage_id_str))
        } else {
            ("SELECT COUNT(*) as count FROM storage_boxes", None)
        };
        
        let mut query = sqlx::query(query_str);
        
        if let Some(storage_id_str) = storage_id_str {
            query = query.bind(storage_id_str);
        }
        
        let row = query.fetch_one(&self.pool).await.map_err(DatabaseError::from)?;
        let count: i32 = row.try_get("count").map_err(DatabaseError::from)?;
        
        Ok(count as u64)
    }
}