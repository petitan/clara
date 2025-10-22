//! Statement type checking
//!
//! This module handles type checking for CLARA statements.

use super::TypeChecker;
use crate::ast::*;
use anyhow::Result;

impl<'a> TypeChecker<'a> {
    /// Type check a statement and return its typed form
    ///
    /// Performs comprehensive type checking for all statement types including:
    /// - Variable declarations and assignments
    /// - Control flow (if/while/for/match)
    /// - Function calls
    /// - Array operations
    /// - Return statements
        pub fn check_statement(&mut self, stmt: &Statement, location: &str) -> Result<TypedStatement> {
            match stmt {
                Statement::Declare { name, var_type, value } => {
                    // Check if type is valid
                    if !self.is_valid_type(var_type) {
                        self.logger.error(
                            &format!("Invalid type '{}'", var_type),
                            Some(location.to_string()),
                        );
                    }
    
                    // Type check value
                    let typed_value = if let Some(ref val) = value {
                        let typed_val = self.type_expression(val, location)?;
                        let val_type = self.infer_type(&typed_val)?;

                        if !self.are_types_compatible(var_type, &val_type) {
                            self.logger.error(
                                &format!(
                                    "Cannot assign {} to variable '{}' of type {}",
                                    val_type, name, var_type
                                ),
                                Some(location.to_string()),
                            );
                        }

                        // Phase 2: Handle implicit move for non-Copy types
                        // If the value is a Variable (not explicit Move), it's an implicit move
                        if let TypedExpression::Variable(source_var) = &typed_val {
                            self.ownership.handle_assignment(source_var, location)?;
                        }

                        Some(typed_val)
                    } else {
                        None
                    };
    
                    // Add variable to scope for subsequent statements
                    self.variables.insert(name.clone(), var_type.clone());

                    // Phase 2: Register variable with ownership tracker
                    self.ownership.declare_variable(name, var_type.clone());

                    Ok(TypedStatement::Declare {
                        name: name.clone(),
                        var_type: var_type.clone(),
                        value: typed_value,
                    })
                }
    
                Statement::DeclareMulti { declarations } => {
                    let mut typed_declarations = Vec::new();
    
                    for decl in declarations {
                        // Check if type is valid
                        if !self.is_valid_type(&decl.var_type) {
                            self.logger.error(
                                &format!("Invalid type '{}'", decl.var_type),
                                Some(location.to_string()),
                            );
                        }
    
                        // Type check value
                        let typed_value = if let Some(ref val) = decl.value {
                            let typed_val = self.type_expression(val, location)?;
                            let val_type = self.infer_type(&typed_val)?;

                            if !self.are_types_compatible(&decl.var_type, &val_type) {
                                self.logger.error(
                                    &format!(
                                        "Cannot assign {} to variable '{}' of type {}",
                                        val_type, decl.name, decl.var_type
                                    ),
                                    Some(location.to_string()),
                                );
                            }

                            // Phase 2: Handle implicit move for non-Copy types
                            if let TypedExpression::Variable(source_var) = &typed_val {
                                self.ownership.handle_assignment(source_var, location)?;
                            }

                            Some(typed_val)
                        } else {
                            None
                        };
    
                        // Add variable to scope for subsequent statements
                        self.variables.insert(decl.name.clone(), decl.var_type.clone());

                        // Phase 2: Register variable with ownership tracker
                        self.ownership.declare_variable(&decl.name, decl.var_type.clone());

                        typed_declarations.push(TypedDeclaration {
                            name: decl.name.clone(),
                            var_type: decl.var_type.clone(),
                            value: typed_value,
                        });
                    }
    
                    Ok(TypedStatement::DeclareMulti {
                        declarations: typed_declarations,
                    })
                }
    
                Statement::Assign { name, value } => {
                    // Check if variable exists
                    if !self.variables.contains_key(name) {
                        self.logger.error(
                            &format!("Undefined variable '{}'", name),
                            Some(location.to_string()),
                        );
                        return Ok(TypedStatement::Assign {
                            name: name.clone(),
                            value: TypedExpression::Number(0.0),
                        });
                    }
    
                    let var_type = self.variables[name].clone();
                    let typed_value = self.type_expression(value, location)?;
                    let value_type = self.infer_type(&typed_value)?;
    
                    if !self.are_types_compatible(&var_type, &value_type) {
                        self.logger.error(
                            &format!(
                                "Cannot assign {} to variable '{}' of type {}",
                                value_type, name, var_type
                            ),
                            Some(location.to_string()),
                        );
                    }
    
                    Ok(TypedStatement::Assign {
                        name: name.clone(),
                        value: typed_value,
                    })
                }
    
                Statement::ArraySet { array, index, value } => {
                    // Check if array variable exists
                    if !self.variables.contains_key(array) {
                        self.logger.error(
                            &format!("Undefined array '{}'", array),
                            Some(location.to_string()),
                        );
                    }
    
                    let typed_index = self.type_expression(index, location)?;
                    let typed_value = self.type_expression(value, location)?;
    
                    Ok(TypedStatement::ArraySet {
                        array: array.clone(),
                        index: typed_index,
                        value: typed_value,
                    })
                }
    
                Statement::Return { value } => {
                    let typed_value = if let Some(ref val) = value {
                        Some(self.type_expression(val, location)?)
                    } else {
                        None
                    };
    
                    Ok(TypedStatement::Return { value: typed_value })
                }
    
                Statement::Call { function, args, store_in } => {
                    // Check if function exists
                    if !self.functions.contains_key(function) {
                        self.logger.error(
                            &format!("Undefined function '{}'", function),
                            Some(location.to_string()),
                        );
                        return Ok(TypedStatement::Call {
                            function: function.clone(),
                            args: vec![],
                            store_in: store_in.clone(),
                        });
                    }
    
                    // Clone signature to avoid borrow conflicts with type_expression
                    let signature = self.functions[function].clone();
    
                    // Check argument count
                    if args.len() != signature.params.len() {
                        self.logger.error(
                            &format!(
                                "Function '{}' expects {} args, got {}",
                                function,
                                signature.params.len(),
                                args.len()
                            ),
                            Some(location.to_string()),
                        );
                    }
    
                    // Type check arguments
                    let mut typed_args = Vec::new();
                    for (i, arg) in args.iter().enumerate() {
                        let typed_arg = self.type_expression(arg, location)?;
                        let arg_type = self.infer_type(&typed_arg)?;
    
                        if i < signature.params.len() && !self.are_types_compatible(&signature.params[i], &arg_type) {
                            self.logger.error(
                                &format!(
                                    "Function '{}' arg {}: expected {}, got {}",
                                    function, i, signature.params[i], arg_type
                                ),
                                Some(location.to_string()),
                            );
                        }
    
                        typed_args.push(typed_arg);
                    }
    
                    Ok(TypedStatement::Call {
                        function: function.clone(),
                        args: typed_args,
                        store_in: store_in.clone(),
                    })
                }
    
                Statement::If { condition, then, else_block } => {
                    // Type check condition (must be bool)
                    let typed_condition = self.type_expression(condition, location)?;
                    let cond_type = self.infer_type(&typed_condition)?;
    
                    if cond_type != Type::Bool {
                        self.logger.error(
                            &format!("If condition must be bool, got {}", cond_type),
                            Some(location.to_string()),
                        );
                    }
    
                    // Type check then block
                    let mut typed_then = Vec::new();
                    for stmt in then {
                        typed_then.push(self.check_statement(stmt, location)?);
                    }
    
                    // Type check else block
                    let mut typed_else = Vec::new();
                    for stmt in else_block {
                        typed_else.push(self.check_statement(stmt, location)?);
                    }
    
                    Ok(TypedStatement::If {
                        condition: typed_condition,
                        then: typed_then,
                        else_block: typed_else,
                    })
                }
    
                Statement::While { condition, body } => {
                    // Type check condition (must be bool)
                    let typed_condition = self.type_expression(condition, location)?;
                    let cond_type = self.infer_type(&typed_condition)?;
    
                    if cond_type != Type::Bool {
                        self.logger.error(
                            &format!("While condition must be bool, got {}", cond_type),
                            Some(location.to_string()),
                        );
                    }
    
                    // Type check body (increment loop depth for break/continue validation)
                    self.loop_depth += 1;
                    let mut typed_body = Vec::new();
                    for stmt in body {
                        typed_body.push(self.check_statement(stmt, location)?);
                    }
                    self.loop_depth -= 1;
    
                    Ok(TypedStatement::While {
                        condition: typed_condition,
                        body: typed_body,
                    })
                }
    
                Statement::For { variable, var_type, start, end, body } => {
                    // Type check start and end (must be number)
                    let typed_start = self.type_expression(start, location)?;
                    let typed_end = self.type_expression(end, location)?;
    
                    let start_type = self.infer_type(&typed_start)?;
                    let end_type = self.infer_type(&typed_end)?;
    
                    // Accept any numeric type (int32, int64, float32, float64)
                    let is_numeric_start = start_type.is_numeric();
                    let is_numeric_end = end_type.is_numeric();
    
                    if !is_numeric_start {
                        self.logger.error(
                            &format!("For loop start must be numeric type, got {}", start_type),
                            Some(location.to_string()),
                        );
                    }
    
                    if !is_numeric_end {
                        self.logger.error(
                            &format!("For loop end must be numeric type, got {}", end_type),
                            Some(location.to_string()),
                        );
                    }
    
                    // Add loop variable to scope
                    let old_value = self.variables.insert(variable.clone(), var_type.clone());
    
                    // Type check body (increment loop depth for break/continue validation)
                    self.loop_depth += 1;
                    let mut typed_body = Vec::new();
                    for stmt in body {
                        typed_body.push(self.check_statement(stmt, location)?);
                    }
                    self.loop_depth -= 1;
    
                    // Restore old value or remove
                    if let Some(val) = old_value {
                        self.variables.insert(variable.clone(), val);
                    } else {
                        self.variables.remove(variable);
                    }
    
                    Ok(TypedStatement::For {
                        variable: variable.clone(),
                        var_type: var_type.clone(),
                        start: typed_start,
                        end: typed_end,
                        body: typed_body,
                    })
                }
    
                Statement::Break => {
                    // Validate we're inside a loop
                    if self.loop_depth == 0 {
                        self.logger.error(
                            "Break statement must be inside a loop (while/for)",
                            Some(location.to_string()),
                        );
                    }
                    Ok(TypedStatement::Break)
                }
    
                Statement::Continue => {
                    // Validate we're inside a loop
                    if self.loop_depth == 0 {
                        self.logger.error(
                            "Continue statement must be inside a loop (while/for)",
                            Some(location.to_string()),
                        );
                    }
                    Ok(TypedStatement::Continue)
                }
    
                Statement::Print { value } => {
                    // Type check the value to print
                    let typed_value = self.type_expression(value, location)?;
                    let value_type = self.infer_type(&typed_value)?;
    
                    // Print supports all primitive types
                    if !matches!(
                        value_type,
                        Type::String | Type::Float64 | Type::Bool | Type::Int32 | Type::Int64 | Type::Float32
                    ) {
                        self.logger.error(
                            &format!("Print expects primitive type, got {}", value_type),
                            Some(location.to_string()),
                        );
                    }
    
                    Ok(TypedStatement::Print {
                        value: typed_value,
                    })
                }
    
                Statement::Match { scrutinee, arms } => {
                    // Type check scrutinee
                    let typed_scrutinee = self.type_expression(scrutinee, location)?;
                    let scrutinee_type = self.infer_type(&typed_scrutinee)?;
    
                    // Verify scrutinee is an enum type
                    let scrutinee_type_str = scrutinee_type.to_string();
                    if !self.enums.contains_key(&scrutinee_type_str) {
                        return Err(anyhow::anyhow!(
                            "Match scrutinee must be an enum type, found '{}' at {}",
                            scrutinee_type, location
                        ));
                    }
    
                    // Type check each arm
                    let mut typed_arms = Vec::new();
                    for arm in arms {
                        let typed_pattern = match &arm.pattern {
                            Pattern::EnumVariant { enum_variant } => {
                                // Verify enum exists
                                let enum_def = self.enums.get(&enum_variant.enum_name)
                                    .ok_or_else(|| anyhow::anyhow!(
                                        "Unknown enum '{}' in pattern at {}",
                                        enum_variant.enum_name, location
                                    ))?;
    
                                // Verify variant exists
                                let variant_def = enum_def.variants.iter()
                                    .find(|v| v.name == enum_variant.variant)
                                    .ok_or_else(|| anyhow::anyhow!(
                                        "Unknown variant '{}::{}' at {}",
                                        enum_variant.enum_name, enum_variant.variant, location
                                    ))?;
    
                                // Verify binding count matches field count
                                if enum_variant.bindings.len() != variant_def.fields.len() {
                                    return Err(anyhow::anyhow!(
                                        "Variant '{}::{}' expects {} fields, got {} bindings at {}",
                                        enum_variant.enum_name, enum_variant.variant,
                                        variant_def.fields.len(), enum_variant.bindings.len(),
                                        location
                                    ));
                                }
    
                                // Create bindings with proper types
                                let bindings: Vec<(String, String)> = enum_variant.bindings.iter()
                                    .zip(variant_def.fields.iter())
                                    .map(|(binding, field)| (binding.clone(), field.field_type.to_string()))
                                    .collect();
    
                                TypedPattern::EnumVariant {
                                    enum_name: enum_variant.enum_name.clone(),
                                    variant: enum_variant.variant.clone(),
                                    bindings,
                                }
                            }
                        };
    
                        // Add pattern bindings to variables for arm body type checking
                        let saved_vars = self.variables.clone();
                        match &typed_pattern {
                            TypedPattern::EnumVariant { bindings, .. } => {
                                for (name, var_type) in bindings {
                                    self.variables.insert(name.clone(), Type::from_string(var_type));
                                }
                            }
                        }
    
                        // Type check arm body
                        let typed_body: Vec<TypedStatement> = arm.body.iter()
                            .map(|s| self.check_statement(s, location))
                            .collect::<Result<Vec<_>>>()?;
    
                        // Restore variables
                        self.variables = saved_vars;
    
                        typed_arms.push(TypedMatchArm {
                            pattern: typed_pattern,
                            body: typed_body,
                        });
                    }
    
                    // Infer result type from arms
                    // All arms must have compatible result types
                    let result_type = if typed_arms.is_empty() {
                        Type::Void
                    } else {
                        // Check if any arm has a return statement
                        let first_arm_type = self.infer_arm_result_type(&typed_arms[0].body)?;
    
                        // Verify all arms have the same result type
                        for arm in &typed_arms[1..] {
                            let arm_type = self.infer_arm_result_type(&arm.body)?;
                            if arm_type != first_arm_type {
                                self.logger.error(
                                    &format!(
                                        "Match arms have incompatible types: {} vs {}",
                                        first_arm_type, arm_type
                                    ),
                                    Some(location.to_string()),
                                );
                            }
                        }
    
                        first_arm_type
                    };
    
                    Ok(TypedStatement::Match {
                        scrutinee: typed_scrutinee,
                        arms: typed_arms,
                        result_type,
                    })
                }
    
                Statement::Unknown => {
                    self.logger.warn("Unknown statement type", Some(location.to_string()));
                    Ok(TypedStatement::Return { value: None })
                }
            }
        }
    
}
