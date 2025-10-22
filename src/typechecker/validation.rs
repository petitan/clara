//! Type validation and compatibility checking
//!
//! This module handles type validation, compatibility checking, and helper
//! functions for the type checker.

use super::TypeChecker;
use crate::ast::*;
use anyhow::Result;

impl<'a> TypeChecker<'a> {
    /// Check if a type is valid in the current context
    ///
    /// Validates that:
    /// - Primitive types are always valid
    /// - Named types (structs/enums) are defined
    /// - Generic types (Array, Option, Result) have valid element types
    ///
    /// # Arguments
    ///
    /// * `typ` - The type to validate
    ///
    /// # Returns
    ///
    /// true if the type is valid, false otherwise
    pub fn is_valid_type(&self, typ: &Type) -> bool {
        match typ {
            Type::Float64 | Type::Int32 | Type::Int64 | Type::Float32 | Type::Bool | Type::String | Type::Void => true,
            Type::Array(elem_type) => self.is_valid_type(elem_type),
            Type::Struct(name) | Type::Enum(name) | Type::Name(name) => {
                self.structs.contains_key(name) || self.enums.contains_key(name)
            }
            Type::Option(inner) => self.is_valid_type(inner),
            Type::Result(ok_type, err_type) => {
                self.is_valid_type(ok_type) && self.is_valid_type(err_type)
            }
            Type::BorrowImmut(inner) | Type::BorrowMut(inner) => {
                // Validate the borrowed type
                self.is_valid_type(inner)
            }
        }
    }

    /// Check if two types are compatible for assignment
    ///
    /// Type compatibility rules:
    /// - Exact type match is always compatible
    /// - Numeric types are compatible with each other (implicit conversion)
    /// - Named types resolve to their underlying types
    ///
    /// # Arguments
    ///
    /// * `var_type` - The variable's declared type
    /// * `value_type` - The value's inferred type
    ///
    /// # Returns
    ///
    /// true if assignment is valid, false otherwise
    pub fn are_types_compatible(&self, var_type: &Type, value_type: &Type) -> bool {
        // Exact match
        if var_type == value_type {
            return true;
        }

        // Numeric types are compatible
        let numeric_types = [Type::Float64, Type::Int32, Type::Int64, Type::Float32];
        if numeric_types.contains(var_type) && numeric_types.contains(value_type) {
            return true;
        }

        // Resolve named types
        match (var_type, value_type) {
            (Type::Name(v), Type::Name(val)) => v == val,
            _ => false,
        }
    }

    /// Validate an external WASI function call
    ///
    /// Checks that:
    /// - The module and function are known WASI exports
    /// - Argument count matches expected signature
    /// - Argument types are compatible
    ///
    /// # Arguments
    ///
    /// * `module` - WASI module name (e.g., "wasi_snapshot_preview1")
    /// * `function` - Function name (e.g., "fd_write")
    /// * `args` - Typed argument expressions
    /// * `location` - Error location context
    ///
    /// # Returns
    ///
    /// Return type of the function, or error if validation fails
    ///
    /// # Supported WASI Functions
    ///
    /// - `fd_write(fd: i32, iovs: i32, iovs_len: i32, nwritten: i32) -> i32`
    /// - `fd_read(fd: i32, iovs: i32, iovs_len: i32, nread: i32) -> i32`
    /// - `fd_close(fd: i32) -> i32`
    /// - `fd_seek(fd: i32, offset: i64, whence: i32, newoffset: i32) -> i32`
    /// - `path_open(...) -> i32` - Open file or directory
    /// - `path_create_directory(fd: i32, path: i32, path_len: i32) -> i32`
    /// - `path_remove_directory(fd: i32, path: i32, path_len: i32) -> i32`
    /// - `environ_get(environ: i32, environ_buf: i32) -> i32`
    /// - `environ_sizes_get(environ_count: i32, environ_buf_size: i32) -> i32`
    /// - `clock_time_get(id: i32, precision: i64, time: i32) -> i32`
    /// - `random_get(buf: i32, buf_len: i32) -> i32`
    pub fn validate_external_call(
        &self,
        module: &str,
        function: &str,
        args: &[TypedExpression],
        location: &str,
    ) -> Result<Type> {
        // WASI function signature registry
        let signature = match (module, function) {
            ("wasi_snapshot_preview1", "fd_write") => {
                (vec![Type::Int32, Type::Int32, Type::Int32, Type::Int32], Type::Int32)
            }
            ("wasi_snapshot_preview1", "fd_read") => {
                (vec![Type::Int32, Type::Int32, Type::Int32, Type::Int32], Type::Int32)
            }
            ("wasi_snapshot_preview1", "fd_close") => {
                (vec![Type::Int32], Type::Int32)
            }
            ("wasi_snapshot_preview1", "fd_seek") => {
                (vec![Type::Int32, Type::Int64, Type::Int32, Type::Int32], Type::Int32)
            }
            ("wasi_snapshot_preview1", "path_open") => {
                (vec![Type::Int32, Type::Int32, Type::Int32, Type::Int32, Type::Int32, Type::Int64, Type::Int64, Type::Int32, Type::Int32], Type::Int32)
            }
            ("wasi_snapshot_preview1", "path_create_directory") => {
                (vec![Type::Int32, Type::Int32, Type::Int32], Type::Int32)
            }
            ("wasi_snapshot_preview1", "path_remove_directory") => {
                (vec![Type::Int32, Type::Int32, Type::Int32], Type::Int32)
            }
            ("wasi_snapshot_preview1", "environ_get") => {
                (vec![Type::Int32, Type::Int32], Type::Int32)
            }
            ("wasi_snapshot_preview1", "environ_sizes_get") => {
                (vec![Type::Int32, Type::Int32], Type::Int32)
            }
            ("wasi_snapshot_preview1", "clock_time_get") => {
                (vec![Type::Int32, Type::Int64, Type::Int32], Type::Int32)
            }
            ("wasi_snapshot_preview1", "random_get") => {
                (vec![Type::Int32, Type::Int32], Type::Int32)
            }
            _ => {
                return Err(anyhow::anyhow!(
                    "{}: Unknown WASI function: {}::{}",
                    location,
                    module,
                    function
                ));
            }
        };

        // Validate argument count
        if args.len() != signature.0.len() {
            return Err(anyhow::anyhow!(
                "{}: Function {}::{} expects {} arguments, got {}",
                location,
                module,
                function,
                signature.0.len(),
                args.len()
            ));
        }

        // Validate argument types
        for (i, (arg, expected_type)) in args.iter().zip(signature.0.iter()).enumerate() {
            let arg_type = self.infer_type(arg)?;
            if !self.are_types_compatible(expected_type, &arg_type) {
                return Err(anyhow::anyhow!(
                    "{}: Argument {} of {}::{} has type {:?}, expected {:?}",
                    location,
                    i,
                    module,
                    function,
                    arg_type,
                    expected_type
                ));
            }
        }

        Ok(signature.1)
    }

    /// Check if an expression is a simple variable reference
    ///
    /// Used for optimization and analysis purposes.
    ///
    /// # Arguments
    ///
    /// * `expr` - The expression to check
    ///
    /// # Returns
    ///
    /// true if the expression is a variable reference, false otherwise
    pub fn is_simple_variable(&self, expr: &Expression) -> bool {
        matches!(expr, Expression::String(_))
    }

    /// Check if a statement contains a return
    ///
    /// Recursively searches through statement structures to find return statements.
    /// Used for control flow analysis and ensuring all code paths return a value.
    ///
    /// # Arguments
    ///
    /// * `stmt` - The statement to check
    ///
    /// # Returns
    ///
    /// true if the statement (or any nested statement) contains a return
    pub fn contains_return(&self, stmt: &TypedStatement) -> bool {
        match stmt {
            TypedStatement::Return { .. } => true,
            TypedStatement::If { then, else_block, .. } => {
                then.iter().any(|s| self.contains_return(s))
                    || else_block.iter().any(|s| self.contains_return(s))
            }
            TypedStatement::While { body, .. } | TypedStatement::For { body, .. } => {
                body.iter().any(|s| self.contains_return(s))
            }
            TypedStatement::Match { arms, .. } => {
                arms.iter().any(|arm| arm.body.iter().any(|s| self.contains_return(s)))
            }
            _ => false,
        }
    }
}
