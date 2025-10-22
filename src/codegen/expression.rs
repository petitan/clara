//! Expression code generation
//!
//! This module handles WebAssembly code generation for CLARA expressions.

use super::CodeGenerator;
use crate::ast::*;
use anyhow::Result;

impl<'a> CodeGenerator<'a> {
    /// Generate WebAssembly code for an expression
    ///
    /// Handles all CLARA expression types and generates appropriate WASM instructions.
        pub fn generate_expression(&mut self, expr: &TypedExpression) -> Result<String> {
            match expr {
                TypedExpression::Number(n) => {
                    Ok(format!("{}f64.const {}\n", self.indent_str(), n))
                }
    
                TypedExpression::Bool(b) => {
                    let val = if *b { 1 } else { 0 };
                    Ok(format!("{}i32.const {}\n", self.indent_str(), val))
                }
    
                TypedExpression::Variable(name) => {
                    Ok(format!("{}local.get ${}\n", self.indent_str(), name))
                }
    
                TypedExpression::UnaryOp { operation, operand } => {
                    let mut wat = String::new();
    
                    // Operand
                    wat.push_str(&self.generate_expression(operand)?);
    
                    // Operation
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("{}\n", operation.to_wasm()));
    
                    Ok(wat)
                }
    
                TypedExpression::BinaryOp { operation, left, right } => {
                    let mut wat = String::new();
    
                    // Infer the type of the operands
                    let expr_type = self.infer_expr_type(left);
                    let wasm_op = self.get_wasm_operation(&expr_type, *operation);
    
                    // Special handling for Modulo on floating point types (no native instruction)
                    // Implement: x % y = x - trunc(x / y) * y
                    if matches!(operation, BinaryOperation::Modulo) && (wasm_op.starts_with("f32_") || wasm_op.starts_with("f64_")) {
                        let wasm_type = self.clara_type_to_wasm(&expr_type);
                        // x (duplicate for subtraction later)
                        wat.push_str(&self.generate_expression(left)?);
                        // x (for division)
                        wat.push_str(&self.generate_expression(left)?);
                        // y
                        wat.push_str(&self.generate_expression(right)?);
                        // x / y
                        wat.push_str(&self.indent_str());
                        wat.push_str(&format!("{}.div\n", wasm_type));
                        // trunc(x / y)
                        wat.push_str(&self.indent_str());
                        wat.push_str(&format!("{}.trunc\n", wasm_type));
                        // y (duplicate for multiplication)
                        wat.push_str(&self.generate_expression(right)?);
                        // trunc(x / y) * y
                        wat.push_str(&self.indent_str());
                        wat.push_str(&format!("{}.mul\n", wasm_type));
                        // x - (trunc(x / y) * y)
                        wat.push_str(&self.indent_str());
                        wat.push_str(&format!("{}.sub\n", wasm_type));
                    } else {
                        // PHASE 5.1: Integer overflow protection
                        // For int32/int64 arithmetic operations, use checked helpers
                        let use_checked_helper = matches!(
                            (&expr_type, operation),
                            (Type::Int32, BinaryOperation::Add) |
                            (Type::Int32, BinaryOperation::Subtract) |
                            (Type::Int32, BinaryOperation::Multiply) |
                            (Type::Int32, BinaryOperation::Divide) |
                            (Type::Int32, BinaryOperation::Modulo) |
                            (Type::Int64, BinaryOperation::Add) |
                            (Type::Int64, BinaryOperation::Subtract) |
                            (Type::Int64, BinaryOperation::Multiply) |
                            (Type::Int64, BinaryOperation::Divide) |
                            (Type::Int64, BinaryOperation::Modulo)
                        );
    
                        if use_checked_helper {
                            // Use overflow-checked helper functions
                            let helper_name = match (&expr_type, operation) {
                                (Type::Int32, BinaryOperation::Add) => "$i32_add_checked",
                                (Type::Int32, BinaryOperation::Subtract) => "$i32_sub_checked",
                                (Type::Int32, BinaryOperation::Multiply) => "$i32_mul_checked",
                                (Type::Int32, BinaryOperation::Divide) => "$i32_div_checked",
                                (Type::Int32, BinaryOperation::Modulo) => "$i32_rem_checked",
                                (Type::Int64, BinaryOperation::Add) => "$i64_add_checked",
                                (Type::Int64, BinaryOperation::Subtract) => "$i64_sub_checked",
                                (Type::Int64, BinaryOperation::Multiply) => "$i64_mul_checked",
                                (Type::Int64, BinaryOperation::Divide) => "$i64_div_checked",
                                (Type::Int64, BinaryOperation::Modulo) => "$i64_rem_checked",
                                _ => unreachable!(),
                            };
    
                            // Left operand
                            wat.push_str(&self.generate_expression(left)?);
                            // Type conversion for left operand if needed
                            let left_type = self.infer_expr_type(left);
                            if left_type != expr_type {
                                wat.push_str(&self.generate_type_conversion(&left_type, &expr_type));
                            }
    
                            // Right operand
                            wat.push_str(&self.generate_expression(right)?);
                            // Type conversion for right operand if needed
                            let right_type = self.infer_expr_type(right);
                            if right_type != expr_type {
                                wat.push_str(&self.generate_type_conversion(&right_type, &expr_type));
                            }
    
                            // Call checked helper
                            wat.push_str(&self.indent_str());
                            wat.push_str(&format!("call {}\n", helper_name));
                        } else {
                            // Standard operations (float types, comparisons, etc.)
                            // Left operand
                            wat.push_str(&self.generate_expression(left)?);
    
                            // Right operand
                            wat.push_str(&self.generate_expression(right)?);
    
                            // Type conversion for right operand if needed
                            let right_type = self.infer_expr_type(right);
                            if right_type != expr_type {
                                wat.push_str(&self.generate_type_conversion(&right_type, &expr_type));
                            }
    
                            // Operation
                            wat.push_str(&self.indent_str());
                            wat.push_str(&format!("{}\n", wasm_op));
                        }
                    }
    
                    Ok(wat)
                }
    
                TypedExpression::Call { function, args } => {
                    let mut wat = String::new();
    
                    // Arguments
                    for arg in args {
                        wat.push_str(&self.generate_expression(arg)?);
                    }
    
                    // Call
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("call ${}\n", function));
    
                    Ok(wat)
                }
    
                TypedExpression::StringLiteral(s) => {
                    // Return pointer to string in data section
                    let offset = self.string_pool.get(s).ok_or_else(|| {
                        anyhow::anyhow!("String literal '{}' not found in string pool", s)
                    })?;
                    // Escape string for comment display
                    let escaped_comment = s.replace('\\', "\\\\").replace('\n', "\\n").replace('\r', "\\r").replace('\t', "\\t");
                    Ok(format!("{}i32.const {}  ;; string \"{}\"\n", self.indent_str(), offset, escaped_comment))
                }
    
                TypedExpression::ArrayLiteral { elements, .. } => {
                    let mut wat = String::new();
                    // Create array with length
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("i32.const {}  ;; array length\n", elements.len()));
                    wat.push_str(&self.indent_str());
                    wat.push_str("call $__array_new\n");
    
                    // Set elements if array is non-empty
                    if !elements.is_empty() {
                        // Store array pointer in a temporary local
                        let temp_name = format!("__array_lit_{}", self.array_lit_counter);
                        self.array_lit_counter += 1;
    
                        wat.push_str(&self.indent_str());
                        wat.push_str(&format!("local.set ${}  ;; store array pointer\n", temp_name));
    
                        // Initialize each element
                        for (index, element) in elements.iter().enumerate() {
                            // Load array pointer
                            wat.push_str(&self.indent_str());
                            wat.push_str(&format!("local.get ${}\n", temp_name));
    
                            // Load index
                            wat.push_str(&self.indent_str());
                            wat.push_str(&format!("i32.const {}  ;; element index\n", index));
    
                            // Load element value
                            wat.push_str(&self.generate_expression(element)?);
    
                            // Call __array_set
                            wat.push_str(&self.indent_str());
                            wat.push_str("call $__array_set\n");
                        }
    
                        // Load array pointer back onto stack as return value
                        wat.push_str(&self.indent_str());
                        wat.push_str(&format!("local.get ${}  ;; return array pointer\n", temp_name));
                    }
    
                    Ok(wat)
                }
    
                TypedExpression::ArrayIndex { array, index, .. } => {
                    let mut wat = String::new();
                    // Load array
                    wat.push_str(&self.generate_expression(array)?);
                    // Load index
                    wat.push_str(&self.generate_expression(index)?);
                    // Call __array_get
                    wat.push_str(&self.indent_str());
                    wat.push_str("call $__array_get\n");
                    Ok(wat)
                }
    
                TypedExpression::ArrayNew { length, .. } => {
                    let mut wat = String::new();
                    // Load length
                    wat.push_str(&self.generate_expression(length)?);
                    // Call __array_new
                    wat.push_str(&self.indent_str());
                    wat.push_str("call $__array_new\n");
                    Ok(wat)
                }
    
                TypedExpression::StructLiteral { struct_name, fields, .. } => {
                    let mut wat = String::new();
    
                    // Comment for readability
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!(";; Struct literal: {}\n", struct_name));
    
                    // Get struct definition to calculate proper size
                    let struct_def = self.structs.get(struct_name)
                        .ok_or_else(|| anyhow::anyhow!("Unknown struct '{}'", struct_name))?
                        .clone();
    
                    // Calculate struct size from field types
                    let struct_size: usize = struct_def.fields.iter()
                        .map(|f| self.field_size(&f.field_type))
                        .sum();
    
                    // Get current heap pointer (this will be the struct base address)
                    wat.push_str(&self.indent_str());
                    wat.push_str("global.get $heap_ptr\n");
    
                    // Store each field value
                    for (field_name, field_expr) in fields.iter() {
                        // Get actual offset from struct definition
                        let offset = self.get_field_offset(struct_name, field_name)?;
    
                        // Get field type for proper store instruction
                        let field_def = struct_def.fields.iter()
                            .find(|f| f.name == *field_name)
                            .ok_or_else(|| anyhow::anyhow!("Field '{}' not found", field_name))?;
    
                        wat.push_str(&self.indent_str());
                        wat.push_str(&format!(";; Store field '{}' at offset {}\n", field_name, offset));
    
                        // Duplicate the base pointer on stack
                        wat.push_str(&self.indent_str());
                        wat.push_str("global.get $heap_ptr\n");
    
                        // Add offset if not the first field
                        if offset > 0 {
                            wat.push_str(&self.indent_str());
                            wat.push_str(&format!("i32.const {}\n", offset));
                            wat.push_str(&self.indent_str());
                            wat.push_str("i32.add\n");
                        }
    
                        // Generate the field value expression
                        wat.push_str(&self.generate_expression(field_expr)?);
    
                        // Store the value with correct type
                        wat.push_str(&self.indent_str());
                        match &field_def.field_type {
                            Type::Int32 | Type::Bool => wat.push_str("i32.store\n"),
                            Type::Int64 => wat.push_str("i64.store\n"),
                            Type::Float32 => wat.push_str("f32.store\n"),
                            Type::Float64 => wat.push_str("f64.store\n"),
                            _ => wat.push_str("i32.store\n"), // Pointers
                        }
                    }
    
                    // Update heap pointer
                    wat.push_str(&self.indent_str());
                    wat.push_str("global.get $heap_ptr\n");
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("i32.const {}\n", struct_size));
                    wat.push_str(&self.indent_str());
                    wat.push_str("i32.add\n");
                    wat.push_str(&self.indent_str());
                    wat.push_str("global.set $heap_ptr\n");
    
                    // The first global.get $heap_ptr is still on the stack as the result
                    Ok(wat)
                }
    
                TypedExpression::FieldAccess { object, field, field_type } => {
                    let mut wat = String::new();
    
                    // Generate code to get the struct pointer
                    wat.push_str(&self.generate_expression(object)?);
    
                    // Infer struct type from object
                    let object_type = self.infer_expr_type(object);
                    let struct_name = match &object_type {
                        Type::Struct(name) => name.clone(),
                        Type::Name(name) => {
                            // Check if it's a known struct
                            if self.structs.contains_key(name) {
                                name.clone()
                            } else {
                                return Err(anyhow::anyhow!(
                                    "Cannot access field '{}' on non-struct type '{}'",
                                    field, name
                                ));
                            }
                        }
                        _ => {
                            return Err(anyhow::anyhow!(
                                "Cannot access field '{}' on non-struct type '{}'",
                                field, object_type
                            ));
                        }
                    };
    
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!(";; Field access .{}\n", field));
    
                    // Get actual field offset from struct definition
                    let offset = self.get_field_offset(&struct_name, field)?;
    
                    // Get field type for proper load instruction
                    let field_type_enum = Type::from_string(field_type);
    
                    // Add offset if not zero
                    if offset > 0 {
                        wat.push_str(&self.indent_str());
                        wat.push_str(&format!("i32.const {}\n", offset));
                        wat.push_str(&self.indent_str());
                        wat.push_str("i32.add\n");
                    }
    
                    // Load the value with correct type
                    wat.push_str(&self.indent_str());
                    match &field_type_enum {
                        Type::Int32 | Type::Bool => wat.push_str("i32.load\n"),
                        Type::Int64 => wat.push_str("i64.load\n"),
                        Type::Float32 => wat.push_str("f32.load\n"),
                        Type::Float64 => wat.push_str("f64.load\n"),
                        _ => wat.push_str("i32.load\n"), // Pointers
                    }
    
                    Ok(wat)
                }
    
                TypedExpression::EnumVariant { enum_name, variant, values, .. } => {
                    let mut wat = String::new();
    
                    // Get enum definition
                    let enum_def = self.enums.get(enum_name)
                        .ok_or_else(|| anyhow::anyhow!("Unknown enum '{}' in codegen", enum_name))?;
    
                    // Get variant tag
                    let tag = self.get_variant_tag(enum_def, variant)
                        .ok_or_else(|| anyhow::anyhow!("Unknown variant '{}::{}' in codegen", enum_name, variant))?;
    
                    // Calculate total enum size
                    let total_size = self.enum_total_size(enum_def);
    
                    wat.push_str(&format!(";; Enum variant: {}::{} (tag={}, size={})\n",
                        enum_name, variant, tag, total_size));
    
                    // Get current heap pointer (base address for this enum value)
                    wat.push_str(&self.indent_str());
                    wat.push_str("global.get $heap_ptr\n");
    
                    // Store tag at offset 0
                    wat.push_str(&self.indent_str());
                    wat.push_str("global.get $heap_ptr\n");
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("i32.const {}  ;; tag\n", tag));
                    wat.push_str(&self.indent_str());
                    wat.push_str("i32.store\n");
    
                    // Store field values starting at offset 8 (after tag + padding)
                    let mut offset = 8;
                    for (i, value_expr) in values.iter().enumerate() {
                        let field_type = self.infer_expr_type(value_expr);
                        let field_size = self.field_size(&field_type);
    
                        wat.push_str(&format!(";; Store field {} at offset {}\n", i, offset));
                        wat.push_str(&self.indent_str());
                        wat.push_str("global.get $heap_ptr\n");
                        if offset > 0 {
                            wat.push_str(&self.indent_str());
                            wat.push_str(&format!("i32.const {}\n", offset));
                            wat.push_str(&self.indent_str());
                            wat.push_str("i32.add\n");
                        }
    
                        // Generate the field value
                        wat.push_str(&self.generate_expression(value_expr)?);
    
                        // Store based on field type
                        wat.push_str(&self.indent_str());
                        match field_type {
                            Type::Int32 | Type::Bool => wat.push_str("i32.store\n"),
                            Type::Int64 => wat.push_str("i64.store\n"),
                            Type::Float32 => wat.push_str("f32.store\n"),
                            Type::Float64 => wat.push_str("f64.store\n"),
                            _ => wat.push_str("i32.store\n"), // Pointers
                        }
    
                        offset += field_size;
                    }
    
                    // Update heap pointer
                    wat.push_str(&self.indent_str());
                    wat.push_str("global.get $heap_ptr\n");
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("i32.const {}\n", total_size));
                    wat.push_str(&self.indent_str());
                    wat.push_str("i32.add\n");
                    wat.push_str(&self.indent_str());
                    wat.push_str("global.set $heap_ptr\n");
    
                    // Leave base pointer on stack (at top of expression result)
                    // It's already there from the first global.get at the start
    
                    Ok(wat)
                }
    
                TypedExpression::ExternalCall { module, function, args, .. } => {
                    let mut wat = String::new();

                    wat.push_str(&format!(";; External call: {}::{}\n", module, function));

                    // Push all arguments onto the stack
                    for arg in args {
                        wat.push_str(&self.generate_expression(arg)?);
                    }

                    // Call the external function
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("call ${}\n", function));

                    Ok(wat)
                }

                // Phase 1: Memory Management - Move and Borrow
                // For now, these are treated as simple variable accesses
                // Full ownership tracking will be implemented in Phase 2-3
                TypedExpression::Move { variable, .. } => {
                    // Move is semantically just loading the variable
                    // The ownership transfer is tracked at compile-time
                    Ok(format!("{}local.get ${}\n", self.indent_str(), variable))
                }

                TypedExpression::Borrow { variable, .. } => {
                    // Borrow is also just loading the variable (pointer)
                    // The borrow checking is done at compile-time
                    Ok(format!("{}local.get ${}\n", self.indent_str(), variable))
                }
            }
        }
    
}
