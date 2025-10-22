//! Expression type checking and inference
//!
//! This module handles type checking and type inference for CLARA expressions.

use super::TypeChecker;
use crate::ast::*;
use anyhow::{Context, Result};

impl<'a> TypeChecker<'a> {
    /// Type check an expression and return its typed form
    ///
    /// Performs type checking and inference for all expression types.
    /// Validates type safety and compatibility.
        pub fn type_expression(&mut self, expr: &Expression, location: &str) -> Result<TypedExpression> {
            match expr {
                Expression::Number(n) => Ok(TypedExpression::Number(*n)),
                Expression::Bool(b) => Ok(TypedExpression::Bool(*b)),
                Expression::String(s) => {
                    if self.variables.contains_key(s) {
                        // Phase 2: Check if variable was moved
                        self.ownership.check_can_use(s, location)?;

                        Ok(TypedExpression::Variable(s.clone()))
                    } else {
                        // Treat as string literal if not a variable
                        Ok(TypedExpression::StringLiteral(s.clone()))
                    }
                }
                Expression::Operation { operation, operands } => {
                    // Check for unary operation first
                    if operands.len() == 1 {
                        if let Some(unary_op) = UnaryOperation::from_str(operation) {
                            let operand = self.type_expression(&operands[0], location)?;
                            return Ok(TypedExpression::UnaryOp {
                                operation: unary_op,
                                operand: Box::new(operand),
                            });
                        }
                    }
    
                    // Binary operation
                    if operands.len() != 2 {
                        anyhow::bail!("Operation '{}' requires 1 or 2 operands at {}", operation, location);
                    }
    
                    let left = self.type_expression(&operands[0], location)?;
                    let right = self.type_expression(&operands[1], location)?;
    
                    let op = BinaryOperation::from_str(operation)
                        .with_context(|| format!("Unknown operation: {}", operation))?;
    
                    // STRICT TYPE CHECKING for arithmetic operations
                    if matches!(op, BinaryOperation::Add | BinaryOperation::Subtract | BinaryOperation::Multiply | BinaryOperation::Divide | BinaryOperation::Modulo) {
                        let left_type = self.infer_type(&left)?;
                        let right_type = self.infer_type(&right)?;
    
                        // Check type compatibility
                        let compatible = match (&left_type, &right_type) {
                            // Same types
                            (l, r) if l == r => true,
                            // Integer promotion (int32 + int64 → int64)
                            (Type::Int32 | Type::Int64, Type::Int32 | Type::Int64) => true,
                            // Float promotion (float32 + float64 → float64)
                            (Type::Float32 | Type::Float64, Type::Float32 | Type::Float64) => true,
                            // Generic Float64 literal + typed numeric variable
                            (Type::Float64, t) if t.is_numeric() => true,
                            (t, Type::Float64) if t.is_numeric() => true,
                            // Everything else is incompatible
                            _ => false,
                        };
    
                        if !compatible {
                            self.logger.error(
                                &format!(
                                    "Type mismatch in {:?} operation: cannot combine {} and {} (use explicit type conversion)",
                                    op, left_type, right_type
                                ),
                                Some(location.to_string()),
                            );
                        }
                    }
    
                    Ok(TypedExpression::BinaryOp {
                        operation: op,
                        left: Box::new(left),
                        right: Box::new(right),
                    })
                }
                Expression::Call { function, args, .. } => {
                    let typed_args: Result<Vec<_>> = args
                        .iter()
                        .map(|arg| self.type_expression(arg, location))
                        .collect();
    
                    Ok(TypedExpression::Call {
                        function: function.clone(),
                        args: typed_args?,
                    })
                }
                Expression::StringLiteral { value } => {
                    Ok(TypedExpression::StringLiteral(value.clone()))
                }
                Expression::ArrayLiteral { elements } => {
                    let typed_elements: Result<Vec<_>> = elements
                        .iter()
                        .map(|elem| self.type_expression(elem, location))
                        .collect();
                    let typed_elements = typed_elements?;
    
                    // Infer element type from first element (default to float64 if empty)
                    let element_type = if let Some(first) = typed_elements.first() {
                        self.infer_type(first)?
                    } else {
                        Type::Float64
                    };
    
                    Ok(TypedExpression::ArrayLiteral {
                        element_type,
                        elements: typed_elements,
                    })
                }
                Expression::ArrayIndex { array, index } => {
                    let typed_array = self.type_expression(array, location)?;
                    let typed_index = self.type_expression(index, location)?;
    
                    // Infer element type from array type
                    let array_type = self.infer_type(&typed_array)?;
                    let element_type = match array_type {
                        Type::Array(inner) => *inner,
                        _ => Type::Float64, // Default to float64 if not an array
                    };
    
                    Ok(TypedExpression::ArrayIndex {
                        array: Box::new(typed_array),
                        index: Box::new(typed_index),
                        element_type,
                    })
                }
    
                Expression::StructLiteral { struct_name, fields } => {
                    // Verify struct exists and clone the definition to avoid borrow issues
                    let struct_def = self.structs.get(struct_name)
                        .ok_or_else(|| anyhow::anyhow!(
                            "Unknown struct '{}' at {}",
                            struct_name, location
                        ))?.clone();
    
                    // Check for duplicate fields in the literal
                    let mut seen_fields = std::collections::HashSet::new();
                    for field_init in fields {
                        if !seen_fields.insert(&field_init.name) {
                            self.logger.error(
                                &format!("Duplicate field '{}' in struct literal", field_init.name),
                                Some(location.to_string()),
                            );
                        }
                    }
    
                    // Type check each field
                    let mut typed_fields = Vec::new();
                    for field_init in fields {
                        // Verify field exists in struct definition
                        let field_def = struct_def.fields.iter()
                            .find(|f| f.name == field_init.name)
                            .ok_or_else(|| anyhow::anyhow!(
                                "Unknown field '{}' in struct '{}' at {}",
                                field_init.name, struct_name, location
                            ))?;
    
                        // Type check field value
                        let typed_expr = self.type_expression(&field_init.value, location)?;
                        let expr_type = self.infer_type(&typed_expr)?;
    
                        // Verify field type matches
                        if expr_type != field_def.field_type {
                            self.logger.error(
                                &format!(
                                    "Field '{}' expects type '{}' but got '{}'",
                                    field_init.name, field_def.field_type, expr_type
                                ),
                                Some(location.to_string()),
                            );
                        }
    
                        typed_fields.push((field_init.name.clone(), typed_expr));
                    }
    
                    // Check if all required fields are provided
                    for field_def in &struct_def.fields {
                        if !fields.iter().any(|f| f.name == field_def.name) {
                            self.logger.error(
                                &format!(
                                    "Missing field '{}' in struct '{}' literal",
                                    field_def.name, struct_name
                                ),
                                Some(location.to_string()),
                            );
                        }
                    }
    
                    Ok(TypedExpression::StructLiteral {
                        struct_name: struct_name.clone(),
                        fields: typed_fields,
                        struct_type: struct_name.clone(),
                    })
                }
    
                Expression::FieldAccess { object, field } => {
                    let typed_object = self.type_expression(object, location)?;
                    let object_type = self.infer_type(&typed_object)?;
    
                    // Extract struct name from object type
                    let struct_name = match &object_type {
                        Type::Struct(name) => name.clone(),
                        Type::Name(name) => {
                            // Check if it's a known struct
                            if self.structs.contains_key(name) {
                                name.clone()
                            } else {
                                return Err(anyhow::anyhow!(
                                    "Cannot access field '{}' on non-struct type '{}' at {}",
                                    field, name, location
                                ));
                            }
                        }
                        _ => {
                            return Err(anyhow::anyhow!(
                                "Cannot access field '{}' on non-struct type '{}' at {}",
                                field, object_type, location
                            ));
                        }
                    };
    
                    // Get struct definition
                    let struct_def = self.structs.get(&struct_name)
                        .ok_or_else(|| anyhow::anyhow!(
                            "Unknown struct '{}' at {}",
                            struct_name, location
                        ))?;
    
                    // Find field in struct definition
                    let field_def = struct_def.fields.iter()
                        .find(|f| f.name == *field)
                        .ok_or_else(|| anyhow::anyhow!(
                            "Unknown field '{}' in struct '{}' at {}",
                            field, struct_name, location
                        ))?;
    
                    Ok(TypedExpression::FieldAccess {
                        object: Box::new(typed_object),
                        field: field.clone(),
                        field_type: field_def.field_type.to_string(),
                    })
                }
    
                Expression::EnumVariant { enum_name, variant, values } => {
                    // Verify enum exists
                    let enum_def = self.enums.get(enum_name)
                        .ok_or_else(|| anyhow::anyhow!(
                            "Unknown enum '{}' at {}",
                            enum_name, location
                        ))?;
    
                    // Verify variant exists
                    let variant_def = enum_def.variants.iter()
                        .find(|v| v.name == *variant)
                        .ok_or_else(|| anyhow::anyhow!(
                            "Unknown variant '{}::{}' at {}",
                            enum_name, variant, location
                        ))?;
    
                    // Verify value count matches field count
                    if values.len() != variant_def.fields.len() {
                        return Err(anyhow::anyhow!(
                            "Variant '{}::{}' expects {} fields, got {} values at {}",
                            enum_name, variant,
                            variant_def.fields.len(), values.len(),
                            location
                        ));
                    }
    
                    // Clone field types to avoid borrow conflicts with type_expression
                    let field_types: Vec<Type> = variant_def.fields.iter()
                        .map(|f| f.field_type.clone())
                        .collect();
    
                    // Type check values and verify they match field types
                    let mut typed_values = Vec::new();
                    for (i, value) in values.iter().enumerate() {
                        let typed_value = self.type_expression(value, location)?;
                        let value_type = self.infer_type(&typed_value)?;
                        let expected_type = &field_types[i];
    
                        if !self.are_types_compatible(expected_type, &value_type) {
                            return Err(anyhow::anyhow!(
                                "Variant '{}::{}' field {} expects type '{}', got '{}' at {}",
                                enum_name, variant, i, expected_type, value_type, location
                            ));
                        }
    
                        typed_values.push(typed_value);
                    }
    
                    Ok(TypedExpression::EnumVariant {
                        enum_name: enum_name.clone(),
                        variant: variant.clone(),
                        values: typed_values,
                        enum_type: enum_name.clone(),
                    })
                }
    
                Expression::ExternalCall { external_module, external_function, args } => {
                    // Type check arguments
                    let typed_args: Vec<TypedExpression> = args
                        .iter()
                        .map(|arg| self.type_expression(arg, location))
                        .collect::<Result<Vec<_>>>()?;

                    // Get WASI function signature and validate
                    let return_type = self.validate_external_call(external_module, external_function, &typed_args, location)?;

                    Ok(TypedExpression::ExternalCall {
                        module: external_module.clone(),
                        function: external_function.clone(),
                        args: typed_args,
                        return_type,
                    })
                }

                // Phase 2: Memory Management - Move and Borrow
                Expression::Move { variable } => {
                    // Look up the variable type
                    let var_type = self.variables.get(variable)
                        .ok_or_else(|| anyhow::anyhow!("{}: Variable '{}' not found", location, variable))?
                        .clone();

                    // Phase 2: Mark variable as moved in ownership tracker
                    self.ownership.mark_as_moved(variable, location)?;

                    Ok(TypedExpression::Move {
                        variable: variable.clone(),
                        var_type,
                    })
                }

                Expression::Borrow { variable, mutable } => {
                    // Look up the variable type
                    let var_type = self.variables.get(variable)
                        .ok_or_else(|| anyhow::anyhow!("{}: Variable '{}' not found", location, variable))?
                        .clone();

                    // Create borrow type
                    let borrowed_type = if *mutable {
                        Type::BorrowMut(Box::new(var_type))
                    } else {
                        Type::BorrowImmut(Box::new(var_type))
                    };

                    // Phase 2: Track borrow in ownership tracker
                    self.ownership.add_borrow(variable, *mutable, location)?;

                    Ok(TypedExpression::Borrow {
                        variable: variable.clone(),
                        mutable: *mutable,
                        borrowed_type,
                    })
                }
            }
        }
    

        pub fn infer_type(&self, expr: &TypedExpression) -> Result<Type> {
            match expr {
                TypedExpression::Number(_) => Ok(Type::Float64),
                TypedExpression::Bool(_) => Ok(Type::Bool),
                TypedExpression::StringLiteral(_) => Ok(Type::String),
                TypedExpression::Variable(name) => {
                    if let Some(var_type) = self.variables.get(name) {
                        Ok(var_type.clone())
                    } else {
                        Ok(Type::Name("unknown".to_string()))
                    }
                }
                TypedExpression::UnaryOp { operation, .. } => {
                    Ok(Type::from_string(operation.result_type()))
                }
                TypedExpression::BinaryOp { operation, left, right } => {
                    // For arithmetic operations, infer type from operands
                    match operation {
                        BinaryOperation::Add | BinaryOperation::Subtract
                        | BinaryOperation::Multiply | BinaryOperation::Divide
                        | BinaryOperation::Modulo => {
                            // Get operand types
                            let left_type = self.infer_type(left)?;
                            let right_type = self.infer_type(right)?;
    
                            // STRICT TYPE CHECKING: Only allow same types or compatible numeric types
                            if left_type == Type::Int32 && right_type == Type::Int32 {
                                Ok(Type::Int32)
                            } else if left_type == Type::Int64 && right_type == Type::Int64 {
                                Ok(Type::Int64)
                            } else if matches!(left_type, Type::Int32 | Type::Int64)
                                   && matches!(right_type, Type::Int32 | Type::Int64) {
                                // Mixed int32/int64 -> promote to int64
                                Ok(Type::Int64)
                            } else if left_type == Type::Float32 && right_type == Type::Float32 {
                                Ok(Type::Float32)
                            } else if left_type == Type::Float64 && right_type == Type::Float64 {
                                Ok(Type::Float64)
                            } else if matches!(left_type, Type::Float32 | Type::Float64)
                                   && matches!(right_type, Type::Float32 | Type::Float64) {
                                // Mixed float32/float64 -> promote to float64
                                Ok(Type::Float64)
                            } else if left_type.is_numeric() && right_type.is_numeric() {
                                // Both numeric -> promote to float64 for safety
                                Ok(Type::Float64)
                            } else {
                                // Fallback for edge cases (error already logged in type_expression)
                                Ok(Type::Float64)
                            }
                        },
                        // Comparison operations always return bool
                        _ => Ok(Type::from_string(operation.result_type()))
                    }
                }
                TypedExpression::Call { function, .. } => {
                    if let Some(sig) = self.functions.get(function) {
                        Ok(sig.returns.clone())
                    } else {
                        Ok(Type::Name("unknown".to_string()))
                    }
                }
                TypedExpression::ArrayLiteral { element_type, .. } => {
                    Ok(Type::Array(Box::new(element_type.clone())))
                }
                TypedExpression::ArrayIndex { element_type, .. } => {
                    Ok(element_type.clone())
                }
                TypedExpression::ArrayNew { element_type, .. } => {
                    Ok(Type::Array(Box::new(element_type.clone())))
                }
                TypedExpression::StructLiteral { struct_type, .. } => {
                    Ok(Type::from_string(struct_type))
                }
                TypedExpression::FieldAccess { field_type, .. } => {
                    Ok(Type::from_string(field_type))
                }
                TypedExpression::EnumVariant { enum_type, .. } => {
                    Ok(Type::from_string(enum_type))
                }
    
                TypedExpression::ExternalCall { return_type, .. } => {
                    Ok(return_type.clone())
                }

                TypedExpression::Move { var_type, .. } => {
                    Ok(var_type.clone())
                }

                TypedExpression::Borrow { borrowed_type, .. } => {
                    Ok(borrowed_type.clone())
                }
            }
        }
    

        pub fn infer_arm_result_type(&self, body: &[TypedStatement]) -> Result<Type> {
            if body.is_empty() {
                return Ok(Type::Void);
            }
    
            // Check if the last statement is a Return
            if let Some(TypedStatement::Return { value }) = body.last() {
                if let Some(expr) = value {
                    return self.infer_type(expr);
                } else {
                    return Ok(Type::Void);
                }
            }
    
            // If no explicit return, the result is Void
            Ok(Type::Void)
        }
    
}
