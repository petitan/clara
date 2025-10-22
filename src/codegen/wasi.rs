//! WASI imports and signature management
//!
//! This module handles WebAssembly System Interface (WASI) imports, including
//! automatic import detection and signature validation.

use super::CodeGenerator;
use crate::ast::TypedModule;
use anyhow::Result;

impl<'a> CodeGenerator<'a> {
    /// Generate WASI import declarations for the module
    ///
    /// Automatically imports `fd_write` when print statements are detected,
    /// and processes user-defined imports with signature validation.
    ///
    /// # Arguments
    ///
    /// * `module` - The typed module containing import declarations
    /// * `has_print` - Whether the module contains print statements
    ///
    /// # Returns
    ///
    /// WAT code for all required WASI imports
    ///
    /// # Errors
    ///
    /// Returns error if:
    /// - Import format is invalid (must be "module::function")
    /// - WASI function signature is unknown
    pub fn generate_wasi_imports(&self, module: &TypedModule, has_print: bool) -> Result<String> {
        let mut wat = String::new();
        let mut imported = std::collections::HashSet::new();

        // Auto-import fd_write if print is used
        if has_print {
            wat.push_str(&self.indent_str());
            wat.push_str(";; WASI imports for I/O\n");
            wat.push_str(&self.indent_str());
            wat.push_str("(import \"wasi_snapshot_preview1\" \"fd_write\"\n");
            wat.push_str(&self.indent_str());
            wat.push_str("  (func $fd_write (param i32 i32 i32 i32) (result i32)))\n\n");
            imported.insert("wasi_snapshot_preview1::fd_write".to_string());
        }

        // Process user-defined imports
        for import in &module.imports {
            if imported.contains(import) {
                continue; // Skip if already imported
            }

            // Parse import string: "module::function"
            let parts: Vec<&str> = import.split("::").collect();
            if parts.len() != 2 {
                return Err(anyhow::anyhow!(
                    "Invalid import format: '{}'. Expected 'module::function'",
                    import
                ));
            }

            let module_name = parts[0];
            let function_name = parts[1];

            // Get signature from registry
            let signature = self.get_wasi_signature(module_name, function_name)?;

            wat.push_str(&self.indent_str());
            wat.push_str(&format!(";; Import: {}\n", import));
            wat.push_str(&self.indent_str());
            wat.push_str(&format!("(import \"{}\" \"{}\"\n", module_name, function_name));
            wat.push_str(&self.indent_str());
            wat.push_str(&format!("  (func ${} {}))\n\n", function_name, signature));

            imported.insert(import.clone());
        }

        Ok(wat)
    }

    /// Get WASI function signature from the registry
    ///
    /// # Arguments
    ///
    /// * `module` - WASI module name (e.g., "wasi_snapshot_preview1")
    /// * `function` - WASI function name (e.g., "fd_write")
    ///
    /// # Returns
    ///
    /// WebAssembly function signature string
    ///
    /// # Errors
    ///
    /// Returns error if the WASI function is not in the signature registry
    ///
    /// # Supported WASI Functions
    ///
    /// - `fd_write` - Write to file descriptor
    /// - `fd_read` - Read from file descriptor
    /// - `fd_close` - Close file descriptor
    /// - `fd_seek` - Reposition file offset
    /// - `path_open` - Open file or directory
    /// - `path_create_directory` - Create directory
    /// - `path_remove_directory` - Remove directory
    /// - `environ_get` - Get environment variables
    /// - `environ_sizes_get` - Get environment variable sizes
    /// - `clock_time_get` - Get system time
    /// - `random_get` - Get random bytes
    pub fn get_wasi_signature(&self, module: &str, function: &str) -> Result<String> {
        // WASI signature registry
        let signature = match (module, function) {
            ("wasi_snapshot_preview1", "fd_write") => "(param i32 i32 i32 i32) (result i32)",
            ("wasi_snapshot_preview1", "fd_read") => "(param i32 i32 i32 i32) (result i32)",
            ("wasi_snapshot_preview1", "fd_close") => "(param i32) (result i32)",
            ("wasi_snapshot_preview1", "fd_seek") => "(param i32 i64 i32 i32) (result i32)",
            ("wasi_snapshot_preview1", "path_open") => "(param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)",
            ("wasi_snapshot_preview1", "path_create_directory") => "(param i32 i32 i32) (result i32)",
            ("wasi_snapshot_preview1", "path_remove_directory") => "(param i32 i32 i32) (result i32)",
            ("wasi_snapshot_preview1", "environ_get") => "(param i32 i32) (result i32)",
            ("wasi_snapshot_preview1", "environ_sizes_get") => "(param i32 i32) (result i32)",
            ("wasi_snapshot_preview1", "clock_time_get") => "(param i32 i64 i32) (result i32)",
            ("wasi_snapshot_preview1", "random_get") => "(param i32 i32) (result i32)",
            _ => {
                return Err(anyhow::anyhow!(
                    "Unknown WASI function: {}::{}",
                    module,
                    function
                ));
            }
        };

        Ok(signature.to_string())
    }
}
