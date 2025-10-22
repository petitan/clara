//! JSON AST Parser
//!
//! This module handles parsing of CLARA source files (JSON AST format) into
//! the internal AST representation.
//!
//! # Format
//!
//! CLARA programs are defined as JSON documents with the following structure:
//!
//! ```json
//! {
//!   "module": "example",
//!   "imports": ["wasi_snapshot_preview1::fd_write"],
//!   "structs": [...],
//!   "enums": [...],
//!   "functions": [...]
//! }
//! ```
//!
//! # Validation
//!
//! The parser performs structural validation:
//! - Module name must not be empty
//! - Function names must not be empty
//! - Parameter names must not be empty
//! - Type deserialization is handled by serde
//!
//! # Error Handling
//!
//! Parse errors include:
//! - JSON syntax errors (via serde_json)
//! - Structural validation errors
//! - Line and column information for debugging

use crate::ast::Module;
use crate::logger::Logger;
use anyhow::{Context, Result};

/// JSON AST parser for CLARA programs
///
/// Deserializes JSON input into the internal AST representation
/// and performs structural validation.
pub struct Parser<'a> {
    logger: &'a mut Logger,
}

impl<'a> Parser<'a> {
    /// Create a new parser instance
    ///
    /// # Arguments
    ///
    /// * `logger` - Logger for tracking parse progress and errors
    pub fn new(logger: &'a mut Logger) -> Self {
        Self { logger }
    }

    /// Parse a CLARA source file
    ///
    /// Deserializes JSON input and validates the module structure.
    ///
    /// # Arguments
    ///
    /// * `source` - JSON source code
    /// * `filename` - Source filename for error messages
    ///
    /// # Returns
    ///
    /// Parsed and validated [`Module`] on success
    ///
    /// # Errors
    ///
    /// Returns error if:
    /// - JSON syntax is invalid
    /// - Module structure is invalid
    /// - Required fields are missing or empty
    pub fn parse(&mut self, source: &str, filename: &str) -> Result<Module> {
        self.logger.start_phase("PARSING");

        // Parse JSON
        let module: Module = serde_json::from_str(source)
            .map_err(|e| {
                eprintln!("DEBUG: Serde error details: {}", e);
                eprintln!("DEBUG: Error line: {}, column: {}", e.line(), e.column());
                e
            })
            .with_context(|| format!("Failed to parse JSON in {}", filename))?;

        self.logger.success("JSON syntax valid");

        // Validate module structure
        self.validate_module(&module, filename)?;

        if self.logger.has_errors() {
            self.logger.end_phase();
            anyhow::bail!("Parsing failed with errors");
        }

        self.logger.info(&format!("Module: {}", module.module));
        self.logger.info(&format!("Functions: {}", module.functions.len()));
        self.logger.info(&format!("Structs: {}", module.structs.len()));

        self.logger.end_phase();
        Ok(module)
    }

    fn validate_module(&mut self, module: &Module, filename: &str) -> Result<()> {
        // Module name is required
        if module.module.is_empty() {
            self.logger
                .error("Module name cannot be empty", Some(filename.to_string()));
        }

        // Validate functions
        for (i, func) in module.functions.iter().enumerate() {
            let location = format!("{}.function[{}]", module.module, i);
            self.validate_function(func, &location)?;
        }

        // Warn about unsupported features
        if !module.structs.is_empty() {
            self.logger.warn(
                "Structs not yet supported in MVP",
                Some(module.module.clone()),
            );
        }

        Ok(())
    }

    fn validate_function(
        &mut self,
        func: &crate::ast::Function,
        location: &str,
    ) -> Result<()> {
        // Name is required
        if func.name.is_empty() {
            self.logger
                .error("Function name cannot be empty", Some(location.to_string()));
        }

        // Validate params
        for (i, param) in func.params.iter().enumerate() {
            if param.name.is_empty() {
                self.logger.error(
                    &format!("Function '{}' param {} missing name", func.name, i),
                    Some(location.to_string()),
                );
            }
        }

        // Note: returns type validation removed - Type enum ensures valid type through deserialization

        Ok(())
    }
}
