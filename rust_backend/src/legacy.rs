/// Устаревшие функции для работы с файловой системой
/// Будут удалены после полной миграции на новую архитектуру

use std::ffi::{CStr, CString};
use std::os::raw::c_char;
use std::path::Path;
use walkdir::WalkDir;
use serde::{Deserialize, Serialize};
use regex::Regex;

// Структуры данных для работы с файловой системой
#[derive(Debug, Serialize, Deserialize)]
pub struct FileInfo {
    pub path: String,
    pub name: String,
    pub size: u64,
    pub is_dir: bool,
    pub modified: String,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct FolderAnalysis {
    pub total_files: u64,
    pub total_dirs: u64,
    pub total_size: u64,
    pub files: Vec<FileInfo>,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct SearchResult {
    pub query: String,
    pub results: Vec<FileInfo>,
    pub total_found: u64,
}

// Основные функции для работы с файловой системой

/// Анализирует содержимое папки
pub fn analyze_folder(path: &str) -> Result<FolderAnalysis, String> {
    let path = Path::new(path);
    if !path.exists() {
        return Err("Папка не существует".to_string());
    }
    if !path.is_dir() {
        return Err("Указанный путь не является папкой".to_string());
    }

    let mut total_files = 0u64;
    let mut total_dirs = 0u64;
    let mut total_size = 0u64;
    let mut files = Vec::new();

    for entry in WalkDir::new(path) {
        let entry = match entry {
            Ok(entry) => entry,
            Err(_) => continue,
        };

        let file_path = entry.path();
        let metadata = match file_path.metadata() {
            Ok(metadata) => metadata,
            Err(_) => continue,
        };

        let file_info = FileInfo {
            path: file_path.to_string_lossy().to_string(),
            name: file_path.file_name()
                .unwrap_or_default()
                .to_string_lossy()
                .to_string(),
            size: if metadata.is_file() { metadata.len() } else { 0 },
            is_dir: metadata.is_dir(),
            modified: chrono::DateTime::<chrono::Local>::from(metadata.modified().unwrap_or(std::time::UNIX_EPOCH))
                .format("%Y-%m-%d %H:%M:%S")
                .to_string(),
        };

        if file_info.is_dir {
            total_dirs += 1;
        } else {
            total_files += 1;
            total_size += file_info.size;
        }

        files.push(file_info);
    }

    Ok(FolderAnalysis {
        total_files,
        total_dirs,
        total_size,
        files,
    })
}

/// Ищет файлы по имени или содержимому
pub fn search_files(path: &str, query: &str, search_content: bool) -> Result<SearchResult, String> {
    let path = Path::new(path);
    if !path.exists() || !path.is_dir() {
        return Err("Указанная папка не существует".to_string());
    }

    let regex = match Regex::new(&format!("(?i){}", regex::escape(query))) {
        Ok(regex) => regex,
        Err(_) => return Err("Некорректный поисковый запрос".to_string()),
    };

    let mut results = Vec::new();
    let mut total_found = 0u64;

    for entry in WalkDir::new(path) {
        let entry = match entry {
            Ok(entry) => entry,
            Err(_) => continue,
        };

        let file_path = entry.path();
        let metadata = match file_path.metadata() {
            Ok(metadata) => metadata,
            Err(_) => continue,
        };

        if metadata.is_file() {
            let file_name = file_path.file_name()
                .unwrap_or_default()
                .to_string_lossy();

            // Поиск по имени файла
            if regex.is_match(&file_name) {
                let file_info = FileInfo {
                    path: file_path.to_string_lossy().to_string(),
                    name: file_name.to_string(),
                    size: metadata.len(),
                    is_dir: false,
                    modified: chrono::DateTime::<chrono::Local>::from(metadata.modified().unwrap_or(std::time::UNIX_EPOCH))
                        .format("%Y-%m-%d %H:%M:%S")
                        .to_string(),
                };
                results.push(file_info);
                total_found += 1;
                continue;
            }

            // Поиск по содержимому (только для текстовых файлов)
            if search_content {
                if let Ok(content) = std::fs::read_to_string(file_path) {
                    if regex.is_match(&content) {
                        let file_info = FileInfo {
                            path: file_path.to_string_lossy().to_string(),
                            name: file_name.to_string(),
                            size: metadata.len(),
                            is_dir: false,
                            modified: chrono::DateTime::<chrono::Local>::from(metadata.modified().unwrap_or(std::time::UNIX_EPOCH))
                                .format("%Y-%m-%d %H:%M:%S")
                                .to_string(),
                        };
                        results.push(file_info);
                        total_found += 1;
                    }
                }
            }
        }
    }

    Ok(SearchResult {
        query: query.to_string(),
        results,
        total_found,
    })
}

/// Получает информацию о дисковом пространстве
pub fn get_disk_info(path: &str) -> Result<serde_json::Value, String> {
    let path = Path::new(path);
    if !path.exists() {
        return Err("Путь не существует".to_string());
    }

    // Простая реализация - в реальном приложении можно использовать системные вызовы
    let metadata = path.metadata().map_err(|e| e.to_string())?;
    
    let info = serde_json::json!({
        "path": path.to_string_lossy().to_string(),
        "exists": true,
        "is_dir": metadata.is_dir(),
        "is_file": metadata.is_file(),
        "size": metadata.len(),
        "modified": chrono::DateTime::<chrono::Local>::from(metadata.modified().unwrap_or(std::time::UNIX_EPOCH))
            .format("%Y-%m-%d %H:%M:%S")
            .to_string()
    });

    Ok(info)
}

// FFI функции для интеграции с Dart/Flutter

/// Анализирует папку (FFI)
#[no_mangle]
pub extern "C" fn analyze_folder_ffi(path: *const c_char) -> *mut c_char {
    let c_str = unsafe {
        assert!(!path.is_null());
        CStr::from_ptr(path)
    };
    let path_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_c_string("Ошибка: некорректная строка пути"),
    };

    match analyze_folder(path_str) {
        Ok(analysis) => {
            match serde_json::to_string(&analysis) {
                Ok(json) => create_c_string(&json),
                Err(e) => create_c_string(&format!("Ошибка сериализации: {}", e)),
            }
        }
        Err(e) => create_c_string(&format!("Ошибка анализа: {}", e)),
    }
}

/// Ищет файлы (FFI)
#[no_mangle]
pub extern "C" fn search_files_ffi(path: *const c_char, query: *const c_char, search_content: i32) -> *mut c_char {
    let path_str = unsafe {
        assert!(!path.is_null());
        CStr::from_ptr(path).to_string_lossy().to_string()
    };
    let query_str = unsafe {
        assert!(!query.is_null());
        CStr::from_ptr(query).to_string_lossy().to_string()
    };

    match search_files(&path_str, &query_str, search_content != 0) {
        Ok(result) => {
            match serde_json::to_string(&result) {
                Ok(json) => create_c_string(&json),
                Err(e) => create_c_string(&format!("Ошибка сериализации: {}", e)),
            }
        }
        Err(e) => create_c_string(&format!("Ошибка поиска: {}", e)),
    }
}

/// Получает информацию о диске (FFI)
#[no_mangle]
pub extern "C" fn get_disk_info_ffi(path: *const c_char) -> *mut c_char {
    let c_str = unsafe {
        assert!(!path.is_null());
        CStr::from_ptr(path)
    };
    let path_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return create_c_string("Ошибка: некорректная строка пути"),
    };

    match get_disk_info(path_str) {
        Ok(info) => {
            match serde_json::to_string(&info) {
                Ok(json) => create_c_string(&json),
                Err(e) => create_c_string(&format!("Ошибка сериализации: {}", e)),
            }
        }
        Err(e) => create_c_string(&format!("Ошибка получения информации: {}", e)),
    }
}

/// Освобождает память для строки, возвращенной из Rust (Legacy)
#[no_mangle]
pub extern "C" fn free_c_string_legacy(s: *mut c_char) {
    unsafe {
        if !s.is_null() {
            let _ = CString::from_raw(s);
        }
    }
}

// Вспомогательная функция для создания C строк
fn create_c_string(s: &str) -> *mut c_char {
    CString::new(s).unwrap().into_raw()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_analyze_folder() {
        // Тест с временной папкой
        let temp_dir = std::env::temp_dir();
        let result = analyze_folder(temp_dir.to_str().unwrap());
        assert!(result.is_ok());
    }

    #[test]
    fn test_get_disk_info() {
        let temp_dir = std::env::temp_dir();
        let result = get_disk_info(temp_dir.to_str().unwrap());
        assert!(result.is_ok());
    }
}