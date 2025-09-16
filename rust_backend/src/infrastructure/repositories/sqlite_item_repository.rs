/// SQLite implementation of ItemRepository
/// Handles all database operations for items

use async_trait::async_trait;
use sqlx::{Row, SqlitePool};
use uuid::Uuid;

use crate::domain::entities::Item;
use crate::domain::repositories::{ItemRepository, DatabaseResult};
use crate::infrastructure::errors::DatabaseError;
use crate::infrastructure::database::utils;

/// SQLite repository implementation for items
pub struct SqliteItemRepository {
    pool: SqlitePool,
}

impl SqliteItemRepository {
    /// Creates a new SqliteItemRepository instance
    pub fn new(pool: SqlitePool) -> Self {
        Self { pool }
    }
    
    /// Converts a database row to an Item entity
    fn row_to_item(row: &sqlx::sqlite::SqliteRow) -> DatabaseResult<Item> {
        let id_str: String = row.try_get("id").map_err(DatabaseError::from)?;
        let box_id_str: String = row.try_get("box_id").map_err(DatabaseError::from)?;
        let title: String = row.try_get("title").map_err(DatabaseError::from)?;
        let description: Option<String> = row.try_get("description").map_err(DatabaseError::from)?;
        let image_path: Option<String> = row.try_get("image_path").map_err(DatabaseError::from)?;
        let created_at_str: String = row.try_get("created_at").map_err(DatabaseError::from)?;
        let updated_at_str: String = row.try_get("updated_at").map_err(DatabaseError::from)?;
        let quantity: i32 = row.try_get("quantity").unwrap_or(1);
        let estimated_value: Option<f64> = row.try_get("estimated_value").map_err(DatabaseError::from)?;
        let purchase_date_str: Option<String> = row.try_get("purchase_date").map_err(DatabaseError::from)?;
        let purchase_location: Option<String> = row.try_get("purchase_location").map_err(DatabaseError::from)?;
        let condition: Option<String> = row.try_get("condition").map_err(DatabaseError::from)?;
        let expiry_date_str: Option<String> = row.try_get("expiry_date").map_err(DatabaseError::from)?;
        let notes: Option<String> = row.try_get("notes").map_err(DatabaseError::from)?;
        
        // Log all fields for debugging
        log::info!("Row to item - id: {}", id_str);
        log::info!("Row to item - box_id: {}", box_id_str);
        log::info!("Row to item - title: {}", title);
        log::info!("Row to item - description: {:?}", description);
        log::info!("Row to item - image_path: {:?}", image_path);
        log::info!("Row to item - created_at: {}", created_at_str);
        log::info!("Row to item - updated_at: {}", updated_at_str);
        log::info!("Row to item - quantity: {}", quantity);
        log::info!("Row to item - estimated_value: {:?}", estimated_value);
        log::info!("Row to item - purchase_date: {:?}", purchase_date_str);
        log::info!("Row to item - purchase_location: {:?}", purchase_location);
        log::info!("Row to item - condition: {:?}", condition);
        log::info!("Row to item - expiry_date: {:?}", expiry_date_str);
        log::info!("Row to item - notes: {:?}", notes);
        
        let id = utils::parse_uuid(&id_str)?;
        let box_id = utils::parse_uuid(&box_id_str)?;
        let created_at = utils::parse_datetime(&created_at_str)?;
        let updated_at = utils::parse_datetime(&updated_at_str)?;
        
        let purchase_date = purchase_date_str
            .map(|s| utils::parse_datetime(&s))
            .transpose()?;
        
        let expiry_date = expiry_date_str
            .map(|s| utils::parse_datetime(&s))
            .transpose()?;
        
        Ok(Item {
            id,
            box_id,
            title,
            description,
            image_path,
            created_at,
            updated_at,
            tags: Vec::new(), // Tags will be loaded separately if needed
            quantity: quantity as u32,
            estimated_value,
            purchase_date,
            purchase_location,
            condition,
            expiry_date,
            notes,
        })
    }
}

#[async_trait]
impl ItemRepository for SqliteItemRepository {
    /// Creates a new item in the database
    async fn create(&self, item: Item) -> DatabaseResult<Item> {
        let id_str = utils::format_uuid(&item.id);
        let box_id_str = utils::format_uuid(&item.box_id);
        let created_at_str = item.created_at.to_rfc3339();
        let updated_at_str = item.updated_at.to_rfc3339();
        let purchase_date_str = item.purchase_date.map(|d| d.to_rfc3339());
        let expiry_date_str = item.expiry_date.map(|d| d.to_rfc3339());
        
        // Log detailed information about the item being inserted
        log::info!("Creating item with ID: {}", item.id);
        log::info!("Item title: {}", item.title);
        log::info!("Item image_path: {:?}", item.image_path);
        log::info!("Item description: {:?}", item.description);
        
        let result = sqlx::query(
            r#"
            INSERT INTO items (id, box_id, title, description, image_path, created_at, updated_at, 
                              quantity, estimated_value, purchase_date, purchase_location, 
                              condition, expiry_date, notes)
            VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12, ?13, ?14)
            "#
        )
        .bind(&id_str)
        .bind(&box_id_str)
        .bind(&item.title)
        .bind(&item.description)
        .bind(&item.image_path)
        .bind(&created_at_str)
        .bind(&updated_at_str)
        .bind(item.quantity as i32)
        .bind(item.estimated_value)
        .bind(&purchase_date_str)
        .bind(&item.purchase_location)
        .bind(&item.condition)
        .bind(&expiry_date_str)
        .bind(&item.notes)
        .execute(&self.pool)
        .await
        .map_err(DatabaseError::from)?;
        
        if result.rows_affected() == 0 {
            return Err(DatabaseError::query_error("Не удалось создать предмет"));
        }
        
        log::info!("Создан новый предмет с ID: {}", item.id);
        // Log the image_path of the item being created
        log::info!("Item being created has image_path: {:?}", item.image_path);
        // Return the item as it was actually saved in the database
        let created_item = self.find_by_id(item.id).await?
            .ok_or_else(|| DatabaseError::not_found("Предмет", "созданный"))?;
        // Log the image_path of the created item
        log::info!("Created item has image_path: {:?}", created_item.image_path);
        Ok(created_item)
    }
    
    /// Finds an item by its ID
    async fn find_by_id(&self, id: Uuid) -> DatabaseResult<Option<Item>> {
        let id_str = utils::format_uuid(&id);
        
        let row = sqlx::query(
            r#"
            SELECT id, box_id, title, description, image_path, created_at, updated_at,
                   quantity, estimated_value, purchase_date, purchase_location, 
                   condition, expiry_date, notes
            FROM items 
            WHERE id = ?1
            "#
        )
        .bind(&id_str)
        .fetch_optional(&self.pool)
        .await
        .map_err(DatabaseError::from)?;
        
        match row {
            Some(row) => {
                let item = Self::row_to_item(&row)?;
                Ok(Some(item))
            },
            None => Ok(None)
        }
    }
    
    /// Updates an existing item
    async fn update(&self, item: Item) -> DatabaseResult<Item> {
        let id_str = utils::format_uuid(&item.id);
        let updated_at_str = chrono::Utc::now().to_rfc3339();
        let purchase_date_str = item.purchase_date.map(|d| d.to_rfc3339());
        let expiry_date_str = item.expiry_date.map(|d| d.to_rfc3339());
        
        let result = sqlx::query(
            r#"
            UPDATE items 
            SET title = ?2, description = ?3, image_path = ?4, updated_at = ?5,
                quantity = ?6, estimated_value = ?7, purchase_date = ?8, 
                purchase_location = ?9, condition = ?10, expiry_date = ?11, notes = ?12
            WHERE id = ?1
            "#
        )
        .bind(&id_str)
        .bind(&item.title)
        .bind(&item.description)
        .bind(&item.image_path)
        .bind(&updated_at_str)
        .bind(item.quantity as i32)
        .bind(item.estimated_value)
        .bind(&purchase_date_str)
        .bind(&item.purchase_location)
        .bind(&item.condition)
        .bind(&expiry_date_str)
        .bind(&item.notes)
        .execute(&self.pool)
        .await
        .map_err(DatabaseError::from)?;
        
        if result.rows_affected() == 0 {
            return Err(DatabaseError::not_found("Предмет", &id_str));
        }
        
        // Return the updated item
        self.find_by_id(item.id).await?
            .ok_or_else(|| DatabaseError::not_found("Предмет", "обновленный"))
    }
    
    /// Deletes an item by ID
    async fn delete(&self, id: Uuid) -> DatabaseResult<bool> {
        let id_str = utils::format_uuid(&id);
        
        let result = sqlx::query("DELETE FROM items WHERE id = ?1")
            .bind(&id_str)
            .execute(&self.pool)
            .await
            .map_err(DatabaseError::from)?;
        
        Ok(result.rows_affected() > 0)
    }
    
    /// Finds all items in a specific box
    async fn find_by_box_id(&self, box_id: Uuid) -> DatabaseResult<Vec<Item>> {
        let box_id_str = utils::format_uuid(&box_id);
        
        let rows = sqlx::query(
            r#"
            SELECT id, box_id, title, description, image_path, created_at, updated_at,
                   quantity, estimated_value, purchase_date, purchase_location, 
                   condition, expiry_date, notes
            FROM items 
            WHERE box_id = ?1
            ORDER BY created_at ASC
            "#
        )
        .bind(&box_id_str)
        .fetch_all(&self.pool)
        .await
        .map_err(DatabaseError::from)?;
        
        let mut items = Vec::new();
        for row in rows {
            let item = Self::row_to_item(&row)?;
            items.push(item);
        }
        
        Ok(items)
    }
    
    /// Finds items by title pattern
    async fn find_by_title_pattern(&self, title_pattern: &str, box_id: Option<Uuid>) -> DatabaseResult<Vec<Item>> {
        let pattern = format!("%{}%", title_pattern);
        
        let query_str = if box_id.is_some() {
            r#"
            SELECT id, box_id, title, description, image_path, created_at, updated_at,
                   quantity, estimated_value, purchase_date, purchase_location, 
                   condition, expiry_date, notes
            FROM items 
            WHERE title LIKE ?1 COLLATE NOCASE AND box_id = ?2
            ORDER BY title ASC
            "#
        } else {
            r#"
            SELECT id, box_id, title, description, image_path, created_at, updated_at,
                   quantity, estimated_value, purchase_date, purchase_location, 
                   condition, expiry_date, notes
            FROM items 
            WHERE title LIKE ?1 COLLATE NOCASE
            ORDER BY title ASC
            "#
        };
        
        let mut query = sqlx::query(query_str).bind(&pattern);
        
        if let Some(box_id) = box_id {
            let box_id_str = utils::format_uuid(&box_id);
            query = query.bind(box_id_str);
        }
        
        let rows = query.fetch_all(&self.pool).await.map_err(DatabaseError::from)?;
        
        let mut items = Vec::new();
        for row in rows {
            let item = Self::row_to_item(&row)?;
            items.push(item);
        }
        
        Ok(items)
    }
    
    /// Finds items by tags (stub implementation - tags logic can be implemented later)
    async fn find_by_tags(&self, tag_names: &[String], match_all: bool) -> DatabaseResult<Vec<Item>> {
        // For now, return empty list - tag functionality can be implemented later
        let _ = (tag_names, match_all);
        Ok(Vec::new())
    }
    
    /// Finds items with expiring dates
    async fn find_expiring_soon(&self, days_ahead: u32) -> DatabaseResult<Vec<Item>> {
        let future_date = chrono::Utc::now() + chrono::Duration::days(days_ahead as i64);
        let future_date_str = future_date.to_rfc3339();
        
        let rows = sqlx::query(
            r#"
            SELECT id, box_id, title, description, image_path, created_at, updated_at,
                   quantity, estimated_value, purchase_date, purchase_location, 
                   condition, expiry_date, notes
            FROM items 
            WHERE expiry_date IS NOT NULL AND expiry_date <= ?1
            ORDER BY expiry_date ASC
            "#
        )
        .bind(&future_date_str)
        .fetch_all(&self.pool)
        .await
        .map_err(DatabaseError::from)?;
        
        let mut items = Vec::new();
        for row in rows {
            let item = Self::row_to_item(&row)?;
            items.push(item);
        }
        
        Ok(items)
    }
    
    /// Gets the total count of items
    async fn count(&self, box_id: Option<Uuid>) -> DatabaseResult<u64> {
        let (query_str, box_id_str) = if let Some(box_id) = box_id {
            let box_id_str = utils::format_uuid(&box_id);
            ("SELECT COUNT(*) as count FROM items WHERE box_id = ?1", Some(box_id_str))
        } else {
            ("SELECT COUNT(*) as count FROM items", None)
        };
        
        let mut query = sqlx::query(query_str);
        
        if let Some(box_id_str) = box_id_str {
            query = query.bind(box_id_str);
        }
        
        let row = query.fetch_one(&self.pool).await.map_err(DatabaseError::from)?;
        let count: i32 = row.try_get("count").map_err(DatabaseError::from)?;
        
        Ok(count as u64)
    }
    
    /// Moves an item to a different box
    async fn move_to_box(&self, item_id: Uuid, new_box_id: Uuid) -> DatabaseResult<bool> {
        let item_id_str = utils::format_uuid(&item_id);
        let new_box_id_str = utils::format_uuid(&new_box_id);
        let updated_at_str = chrono::Utc::now().to_rfc3339();
        
        let result = sqlx::query(
            "UPDATE items SET box_id = ?1, updated_at = ?2 WHERE id = ?3"
        )
        .bind(&new_box_id_str)
        .bind(&updated_at_str)
        .bind(&item_id_str)
        .execute(&self.pool)
        .await
        .map_err(DatabaseError::from)?;
        
        Ok(result.rows_affected() > 0)
    }
}