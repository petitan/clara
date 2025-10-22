//! Function type checking and signature collection
//!
//! This module handles function signature collection, validation,
//! and type checking of function bodies.

use super::{TypeChecker, FunctionSignature};
use crate::ast::*;
use anyhow::Result;

impl<'a> TypeChecker<'a> {
    /// Collect function signatures from the module
    ///
    /// Builds a registry of all functions with their parameter and return types.
    /// Used for validating function calls before checking function bodies.
        pub fn collect_signatures(&mut self, module: &Module) -> Result<()> {
            for func in &module.functions {
                let signature = FunctionSignature {
                    params: func.params.iter().map(|p| p.param_type.clone()).collect(),
                    returns: func.returns.clone(),
                };
    
                // Both short and full name
                self.functions
                    .insert(func.name.clone(), signature.clone());
                self.functions.insert(
                    format!("{}.{}", module.module, func.name),
                    signature,
                );
            }
    
            self.logger
                .info(&format!("Collected {} function signatures", self.functions.len() / 2));
            Ok(())
        }
    

        pub fn check_function(&mut self, func: &Function, module_name: &str) -> Result<TypedFunction> {
            let location = format!("{}.{}", module_name, func.name);
            self.logger.info(&format!("Checking function: {}", func.name));
    
            // STRICT DbC: Every function must have at least one contract
            if func.requires.is_empty() && func.ensures.is_empty() {
                self.logger.error(
                    &format!(
                        "Function '{}' must have at least one contract (requires or ensures)",
                        func.name
                    ),
                    Some(location.clone()),
                );
                self.logger.info("Design by Contract (DbC) is mandatory in CLARA");
                self.logger.info("Add 'requires' for preconditions or 'ensures' for postconditions");
            }
    
            // New scope
            self.variables.clear();
    
            // Add parameters to scope
            for param in &func.params {
                self.variables
                    .insert(param.name.clone(), param.param_type.clone());
            }
    
            // Extract locals
            let locals = self.extract_locals(&func.body);
    
            // Add locals to scope
            for local in &locals {
                self.variables
                    .insert(local.name.clone(), local.var_type.clone());
            }
    
            // Type check requires (preconditions)
            let mut typed_requires = Vec::new();
            for contract in &func.requires {
                let typed_cond = self.type_expression(&contract.condition, &location)?;
                let cond_type = self.infer_type(&typed_cond)?;
    
                if cond_type != Type::Bool {
                    self.logger.error(
                        &format!("Precondition must be boolean, got {}", cond_type),
                        Some(location.clone()),
                    );
                }
    
                typed_requires.push(TypedContract {
                    condition: typed_cond,
                    message: contract.message.clone(),
                });
            }
    
            // Type check ensures (postconditions) - "result" refers to return value
            let mut typed_ensures = Vec::new();
    
            // Check if user declared 'result' as a local, or if we need to add it temporarily
            let user_has_result = locals.iter().any(|l| l.name == "result");
            let need_temp_result = func.returns != Type::Void && !user_has_result;
    
            if need_temp_result {
                // Add 'result' temporarily for postcondition type checking
                self.variables.insert("result".to_string(), func.returns.clone());
            } else if user_has_result && func.returns != Type::Void {
                // Verify user's 'result' type matches return type
                if let Some(local) = locals.iter().find(|l| l.name == "result") {
                    if local.var_type != func.returns {
                        self.logger.error(
                            &format!(
                                "Local variable 'result' has type '{}' but function returns '{}'",
                                local.var_type, func.returns
                            ),
                            Some(location.clone()),
                        );
                    }
                }
            }
    
            for contract in &func.ensures {
                let typed_cond = self.type_expression(&contract.condition, &location)?;
                let cond_type = self.infer_type(&typed_cond)?;
    
                if cond_type != Type::Bool {
                    self.logger.error(
                        &format!("Postcondition must be boolean, got {}", cond_type),
                        Some(location.clone()),
                    );
                }
    
                typed_ensures.push(TypedContract {
                    condition: typed_cond,
                    message: contract.message.clone(),
                });
            }
    
            // Remove 'result' only if we added it temporarily
            if need_temp_result {
                self.variables.remove("result");
            }
    
            // Type check body
            let mut has_return = false;
            let mut typed_body = Vec::new();
    
            for stmt in &func.body {
                let typed_stmt = self.check_statement(stmt, &location)?;
    
                if self.contains_return(&typed_stmt) {
                    has_return = true;
                }
    
                if matches!(typed_stmt, TypedStatement::Return { .. }) {
    
                    // Check return value type
                    if let TypedStatement::Return { ref value } = typed_stmt {
                        if func.returns == Type::Void && value.is_some() {
                            self.logger.error(
                                &format!("Function '{}' returns void but has return value", func.name),
                                Some(location.clone()),
                            );
                        } else if func.returns != Type::Void {
                            if let Some(ref val) = value {
                                let val_type = self.infer_type(val)?;
                                if val_type != func.returns {
                                    self.logger.error(
                                        &format!(
                                            "Function '{}' returns {} but declared {}",
                                            func.name, val_type, func.returns
                                        ),
                                        Some(location.clone()),
                                    );
                                }
                            } else {
                                self.logger.error(
                                    &format!("Function '{}' must return {}", func.name, func.returns),
                                    Some(location.clone()),
                                );
                            }
                        }
                    }
                }
    
                typed_body.push(typed_stmt);
            }
    
            // Check for return statement
            if func.returns != Type::Void && !has_return {
                self.logger.error(
                    &format!(
                        "Function '{}' must return {} but has no return statement",
                        func.name, func.returns
                    ),
                    Some(location),
                );
            }
    
            Ok(TypedFunction {
                name: func.name.clone(),
                visibility: func.visibility,
                params: func.params.clone(),
                returns: func.returns.clone(),
                requires: typed_requires,
                ensures: typed_ensures,
                body: typed_body,
                locals,
            })
        }
    
        /// Check if an expression is a simple variable reference

        pub fn extract_locals(&self, body: &[Statement]) -> Vec<LocalVariable> {
            let mut locals = Vec::new();
            let mut match_temp_counter = 0;
            self.extract_locals_impl(body, &mut locals, &mut match_temp_counter);
            locals
        }
    

        pub fn extract_locals_impl(&self, body: &[Statement], locals: &mut Vec<LocalVariable>, match_temp_counter: &mut usize) {
            for stmt in body {
                match stmt {
                    Statement::Declare { name, var_type, .. } => {
                        locals.push(LocalVariable {
                            name: name.clone(),
                            var_type: var_type.clone(),
                        });
                    }
                    Statement::DeclareMulti { declarations } => {
                        for decl in declarations {
                            locals.push(LocalVariable {
                                name: decl.name.clone(),
                                var_type: decl.var_type.clone(),
                            });
                        }
                    }
                    Statement::For { variable, var_type, body, .. } => {
                        // FOR loop variable is a local
                        locals.push(LocalVariable {
                            name: variable.clone(),
                            var_type: var_type.clone(),
                        });
                        // Recursively extract from loop body
                        self.extract_locals_impl(body, locals, match_temp_counter);
                    }
                    Statement::If { then, else_block, .. } => {
                        self.extract_locals_impl(then, locals, match_temp_counter);
                        self.extract_locals_impl(else_block, locals, match_temp_counter);
                    }
                    Statement::While { body, .. } => {
                        self.extract_locals_impl(body, locals, match_temp_counter);
                    }
                    Statement::Match { scrutinee, arms } => {
                        // Check if scrutinee is a non-variable expression
                        // If so, add a temporary local to store it
                        if !self.is_simple_variable(scrutinee) {
                            // Add temporary local for scrutinee
                            let temp_name = format!("__match_scrutinee_{}", match_temp_counter);
                            *match_temp_counter += 1;
    
                            // Infer the type from the scrutinee
                            // For enum match, we can infer from the pattern
                            if let Some(first_arm) = arms.first() {
                                let Pattern::EnumVariant { enum_variant } = &first_arm.pattern;
                                if self.enums.get(&enum_variant.enum_name).is_some() {
                                    locals.push(LocalVariable {
                                        name: temp_name,
                                        var_type: Type::Enum(enum_variant.enum_name.clone()),
                                    });
                                }
                            }
                        }
    
                        // Extract pattern bindings and locals from arm bodies
                        for arm in arms {
                            match &arm.pattern {
                                Pattern::EnumVariant { enum_variant } => {
                                    // Add pattern bindings as locals
                                    // We need to determine their types from the enum definition
                                    if let Some(enum_def) = self.enums.get(&enum_variant.enum_name) {
                                        if let Some(variant_def) = enum_def.variants.iter().find(|v| v.name == enum_variant.variant) {
                                            for (i, binding) in enum_variant.bindings.iter().enumerate() {
                                                if i < variant_def.fields.len() {
                                                    locals.push(LocalVariable {
                                                        name: binding.clone(),
                                                        var_type: variant_def.fields[i].field_type.clone(),
                                                    });
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            // Recursively extract from arm body
                            self.extract_locals_impl(&arm.body, locals, match_temp_counter);
                        }
                    }
                    _ => {}
                }
            }
        }
    
}
