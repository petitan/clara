//! Type conversion and utilities for WebAssembly code generation
//!
//! This module handles:
//! - CLARA type → WASM type mapping
//! - Type inference from expressions
//! - Type conversion generation
//! - Binary operation type resolution
//! - Struct field size calculation and offset computation
//! - Enum size calculation and variant tag resolution

use super::CodeGenerator;
use crate::ast::*;
use anyhow::Result;

impl<'a> CodeGenerator<'a> {
    /// Convert CLARA type to WebAssembly type
    ///
    /// # Type Mapping
    ///
    /// - `Int32`, `Bool` → `i32`
    /// - `Int64` → `i64`
    /// - `Float32` → `f32`
    /// - `Float64`, `number` → `f64`
    /// - `String`, `Array`, `Struct`, `Enum`, `Option`, `Result` → `i32` (pointer)
    /// - `Void` → `void`
    ///
    /// # Arguments
    ///
    /// * `clara_type` - The CLARA type to convert
    ///
    /// # Returns
    ///
    /// WebAssembly type string
    pub fn clara_type_to_wasm(&self, clara_type: &Type) -> &'static str {
        use crate::ast::Type as T;
        match clara_type {
            T::Int32 => "i32",
            T::Int64 => "i64",
            T::Float32 => "f32",
            T::Float64 => "f64",
            T::Bool => "i32",
            T::String => "i32", // pointer
            T::Void => "void",
            T::Array(_) => "i32", // pointer
            T::Struct(_) => "i32", // pointer
            T::Enum(_) => "i32", // pointer
            T::Option(_) => "i32", // pointer
            T::Result(_, _) => "i32", // pointer
            T::BorrowImmut(_) => "i32", // pointer (borrow is a reference)
            T::BorrowMut(_) => "i32", // pointer (mutable borrow is also a reference)
            T::Name(s) => {
                // Fallback for unresolved types - parse string
                match s.as_str() {
                    "number" => "f64",
                    "bool" | "boolean" => "i32",
                    "string" | "str" => "i32",
                    "int32" | "i32" => "i32",
                    "int64" | "i64" => "i64",
                    "float32" | "f32" => "f32",
                    "float64" | "f64" => "f64",
                    "void" => "void",
                    _ if s.starts_with("array<") => "i32",
                    _ => "i32", // Unknown types (likely structs) are pointers
                }
            }
        }
    }

    /// Infer the CLARA type of an expression
    ///
    /// Uses type information from:
    /// - Literal values (numbers, booleans, strings)
    /// - Variable types from `local_types` map
    /// - Binary/unary operation operands
    /// - Array/struct/enum types
    /// - Function call return types
    ///
    /// # Arguments
    ///
    /// * `expr` - The expression to infer type from
    ///
    /// # Returns
    ///
    /// The inferred CLARA type (defaults to Float64 for ambiguous cases)
    pub fn infer_expr_type(&self, expr: &TypedExpression) -> Type {
        match expr {
            TypedExpression::Number(_) => Type::Float64,
            TypedExpression::Bool(_) => Type::Bool,
            TypedExpression::StringLiteral(_) => Type::String,
            TypedExpression::Variable(name) => {
                self.local_types.get(name).cloned().unwrap_or(Type::Float64)
            }
            TypedExpression::BinaryOp { left, .. } => {
                // Binary operation type is the same as left operand
                self.infer_expr_type(left)
            }
            TypedExpression::UnaryOp { operand, .. } => {
                self.infer_expr_type(operand)
            }
            TypedExpression::ArrayLiteral { element_type, .. } => {
                Type::Array(Box::new(element_type.clone()))
            }
            TypedExpression::ArrayIndex { element_type, .. } => {
                element_type.clone()
            }
            TypedExpression::ArrayNew { element_type, .. } => {
                Type::Array(Box::new(element_type.clone()))
            }
            TypedExpression::Call { .. } => {
                // Function calls - default to float64
                Type::Float64
            }
            TypedExpression::StructLiteral { struct_type, .. } => {
                Type::from_string(struct_type)
            }
            TypedExpression::FieldAccess { field_type, .. } => {
                Type::from_string(field_type)
            }
            TypedExpression::EnumVariant { enum_type, .. } => {
                Type::from_string(enum_type)
            }
            TypedExpression::ExternalCall { return_type, .. } => {
                return_type.clone()
            }
            TypedExpression::Move { var_type, .. } => {
                var_type.clone()
            }
            TypedExpression::Borrow { borrowed_type, .. } => {
                borrowed_type.clone()
            }
        }
    }

    /// Generate WebAssembly type conversion instructions
    ///
    /// Generates WASM instructions to convert between numeric types.
    /// Returns empty string if no conversion is needed.
    ///
    /// # Supported Conversions
    ///
    /// ## From f64
    /// - f64 → i32: `i32.trunc_f64_s`
    /// - f64 → i64: `i64.trunc_f64_s`
    /// - f64 → f32: `f32.demote_f64`
    ///
    /// ## From i32
    /// - i32 → f64: `f64.convert_i32_s`
    /// - i32 → i64: `i64.extend_i32_s`
    /// - i32 → f32: `f32.convert_i32_s`
    ///
    /// ## From i64
    /// - i64 → i32: `i32.wrap_i64`
    /// - i64 → f64: `f64.convert_i64_s`
    /// - i64 → f32: `f32.convert_i64_s`
    ///
    /// ## From f32
    /// - f32 → f64: `f64.promote_f32`
    /// - f32 → i32: `i32.trunc_f32_s`
    /// - f32 → i64: `i64.trunc_f32_s`
    ///
    /// # Arguments
    ///
    /// * `from_type` - Source CLARA type
    /// * `to_type` - Target CLARA type
    ///
    /// # Returns
    ///
    /// WAT code for type conversion (empty if types match)
    pub fn generate_type_conversion(&self, from_type: &Type, to_type: &Type) -> String {
        let from_wasm = self.clara_type_to_wasm(from_type);
        let to_wasm = self.clara_type_to_wasm(to_type);

        // No conversion needed if types match
        if from_wasm == to_wasm {
            return String::new();
        }

        let mut wat = String::new();
        wat.push_str(&self.indent_str());

        match (from_wasm, to_wasm) {
            // f64 → i32
            ("f64", "i32") => wat.push_str("i32.trunc_f64_s\n"),
            // f64 → i64
            ("f64", "i64") => wat.push_str("i64.trunc_f64_s\n"),
            // f64 → f32
            ("f64", "f32") => wat.push_str("f32.demote_f64\n"),

            // i32 → f64
            ("i32", "f64") => wat.push_str("f64.convert_i32_s\n"),
            // i32 → i64
            ("i32", "i64") => wat.push_str("i64.extend_i32_s\n"),
            // i32 → f32
            ("i32", "f32") => wat.push_str("f32.convert_i32_s\n"),

            // i64 → i32
            ("i64", "i32") => wat.push_str("i32.wrap_i64\n"),
            // i64 → f64
            ("i64", "f64") => wat.push_str("f64.convert_i64_s\n"),
            // i64 → f32
            ("i64", "f32") => wat.push_str("f32.convert_i64_s\n"),

            // f32 → f64
            ("f32", "f64") => wat.push_str("f64.promote_f32\n"),
            // f32 → i32
            ("f32", "i32") => wat.push_str("i32.trunc_f32_s\n"),
            // f32 → i64
            ("f32", "i64") => wat.push_str("i64.trunc_f32_s\n"),

            _ => {}, // No conversion or unsupported
        }

        wat
    }

    /// Get WebAssembly operation for a CLARA binary operation
    ///
    /// Maps CLARA binary operations to their WASM equivalents based on type.
    /// Supports arithmetic, comparison, and logical operations for i32, i64, f32, f64.
    ///
    /// # Arguments
    ///
    /// * `clara_type` - The CLARA type of the operands
    /// * `operation` - The binary operation
    ///
    /// # Returns
    ///
    /// WASM operation string (e.g., "i32.add", "f64.lt")
    ///
    /// # Special Cases
    ///
    /// - Modulo for floats returns "f32_modulo" or "f64_modulo" (handled separately)
    /// - Boolean operations (and/or) always use i32 regardless of operand type
    pub fn get_wasm_operation(&self, clara_type: &Type, operation: BinaryOperation) -> String {
        let wasm_type = self.clara_type_to_wasm(clara_type);

        match wasm_type {
            "i32" => match operation {
                BinaryOperation::Add => "i32.add",
                BinaryOperation::Subtract => "i32.sub",
                BinaryOperation::Multiply => "i32.mul",
                BinaryOperation::Divide => "i32.div_s", // signed division
                BinaryOperation::Modulo => "i32.rem_s", // signed remainder
                BinaryOperation::Equal => "i32.eq",
                BinaryOperation::NotEqual => "i32.ne",
                BinaryOperation::Greater => "i32.gt_s",
                BinaryOperation::Less => "i32.lt_s",
                BinaryOperation::GreaterEqual => "i32.ge_s",
                BinaryOperation::LessEqual => "i32.le_s",
                BinaryOperation::And => "i32.and",
                BinaryOperation::Or => "i32.or",
            },
            "i64" => match operation {
                BinaryOperation::Add => "i64.add",
                BinaryOperation::Subtract => "i64.sub",
                BinaryOperation::Multiply => "i64.mul",
                BinaryOperation::Divide => "i64.div_s",
                BinaryOperation::Modulo => "i64.rem_s",
                BinaryOperation::Equal => "i64.eq",
                BinaryOperation::NotEqual => "i64.ne",
                BinaryOperation::Greater => "i64.gt_s",
                BinaryOperation::Less => "i64.lt_s",
                BinaryOperation::GreaterEqual => "i64.ge_s",
                BinaryOperation::LessEqual => "i64.le_s",
                BinaryOperation::And => "i64.and",
                BinaryOperation::Or => "i64.or",
            },
            "f32" => match operation {
                BinaryOperation::Add => "f32.add",
                BinaryOperation::Subtract => "f32.sub",
                BinaryOperation::Multiply => "f32.mul",
                BinaryOperation::Divide => "f32.div",
                BinaryOperation::Modulo => "f32_modulo", // special case, handled separately
                BinaryOperation::Equal => "f32.eq",
                BinaryOperation::NotEqual => "f32.ne",
                BinaryOperation::Greater => "f32.gt",
                BinaryOperation::Less => "f32.lt",
                BinaryOperation::GreaterEqual => "f32.ge",
                BinaryOperation::LessEqual => "f32.le",
                BinaryOperation::And => "i32.and", // boolean operations use i32
                BinaryOperation::Or => "i32.or",
            },
            "f64" | _ => match operation {
                BinaryOperation::Add => "f64.add",
                BinaryOperation::Subtract => "f64.sub",
                BinaryOperation::Multiply => "f64.mul",
                BinaryOperation::Divide => "f64.div",
                BinaryOperation::Modulo => "f64_modulo", // special case, handled separately
                BinaryOperation::Equal => "f64.eq",
                BinaryOperation::NotEqual => "f64.ne",
                BinaryOperation::Greater => "f64.gt",
                BinaryOperation::Less => "f64.lt",
                BinaryOperation::GreaterEqual => "f64.ge",
                BinaryOperation::LessEqual => "f64.le",
                BinaryOperation::And => "i32.and",
                BinaryOperation::Or => "i32.or",
            },
        }.to_string()
    }

    /// Calculate the size of a field in bytes
    ///
    /// # Type Sizes
    ///
    /// - `Int32`, `Bool`, `Float32`: 4 bytes
    /// - `Int64`, `Float64`: 8 bytes
    /// - `String`, `Array`, `Struct`, `Enum`, `Option`, `Result`: 4 bytes (pointer)
    /// - `Void`: 0 bytes
    ///
    /// # Arguments
    ///
    /// * `field_type` - The field type
    ///
    /// # Returns
    ///
    /// Size in bytes
    pub fn field_size(&self, field_type: &Type) -> usize {
        match field_type {
            Type::Int32 | Type::Bool => 4,
            Type::Int64 => 8,
            Type::Float32 => 4,
            Type::Float64 => 8,
            Type::String => 4, // Pointer
            Type::Array(_) => 4, // Pointer
            Type::Struct(_) | Type::Enum(_) | Type::Option(_) | Type::Result { .. } | Type::Name(_) => 4, // Pointer
            Type::BorrowImmut(_) | Type::BorrowMut(_) => 4, // Pointer (borrows are references)
            Type::Void => 0,
        }
    }

    /// Get the byte offset of a field in a struct
    ///
    /// Computes the offset by summing sizes of all preceding fields.
    /// Struct fields are laid out sequentially without padding.
    ///
    /// # Arguments
    ///
    /// * `struct_name` - Name of the struct
    /// * `field_name` - Name of the field
    ///
    /// # Returns
    ///
    /// Byte offset from struct base pointer
    ///
    /// # Errors
    ///
    /// Returns error if:
    /// - Struct is not defined
    /// - Field is not found in struct
    pub fn get_field_offset(&self, struct_name: &str, field_name: &str) -> Result<usize> {
        // Get the struct definition
        let struct_def = self.structs.get(struct_name)
            .ok_or_else(|| anyhow::anyhow!("Unknown struct '{}'", struct_name))?;

        // Calculate offset by summing sizes of fields before this one
        let mut offset = 0;
        for field in &struct_def.fields {
            if field.name == field_name {
                return Ok(offset);
            }
            offset += self.field_size(&field.field_type);
        }

        Err(anyhow::anyhow!(
            "Field '{}' not found in struct '{}'",
            field_name,
            struct_name
        ))
    }

    /// Calculate the maximum data size for an enum (size of largest variant)
    ///
    /// Enums must allocate enough space for the largest variant.
    /// This is used for memory allocation.
    ///
    /// # Arguments
    ///
    /// * `enum_def` - The enum definition
    ///
    /// # Returns
    ///
    /// Size in bytes of the largest variant's data
    pub fn enum_max_data_size(&self, enum_def: &EnumDef) -> usize {
        enum_def.variants.iter()
            .map(|variant| {
                variant.fields.iter()
                    .map(|field| self.field_size(&field.field_type))
                    .sum()
            })
            .max()
            .unwrap_or(0)
    }

    /// Calculate total size of an enum in bytes
    ///
    /// Layout: `[tag: i32] [padding: 4 bytes] [data: max_variant_size]`
    ///
    /// # Arguments
    ///
    /// * `enum_def` - The enum definition
    ///
    /// # Returns
    ///
    /// Total size in bytes (tag + padding + max data size)
    pub fn enum_total_size(&self, enum_def: &EnumDef) -> usize {
        let tag_size = 4;  // i32 tag
        let padding = 4;   // Alignment padding
        let data_size = self.enum_max_data_size(enum_def);
        tag_size + padding + data_size
    }

    /// Get the numeric tag (index) for an enum variant
    ///
    /// Variants are numbered sequentially starting from 0.
    ///
    /// # Arguments
    ///
    /// * `enum_def` - The enum definition
    /// * `variant_name` - Name of the variant
    ///
    /// # Returns
    ///
    /// Variant index, or None if variant not found
    pub fn get_variant_tag(&self, enum_def: &EnumDef, variant_name: &str) -> Option<usize> {
        enum_def.variants.iter()
            .position(|v| v.name == variant_name)
    }
}
