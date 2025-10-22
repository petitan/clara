//! Statement code generation
//!
//! This module handles WebAssembly code generation for CLARA statements.

use super::CodeGenerator;
use crate::ast::*;
use anyhow::Result;

impl<'a> CodeGenerator<'a> {
    /// Generate WebAssembly code for a statement
    ///
    /// Handles all CLARA statement types and generates appropriate WASM instructions.
        pub fn generate_statement(&mut self, stmt: &TypedStatement) -> Result<String> {
            match stmt {
                TypedStatement::Declare { name, var_type, value } => {
                    if let Some(val) = value {
                        let mut wat = self.generate_expression(val)?;
    
                        // Generate type conversion if needed
                        let expr_type = self.infer_expr_type(val);
                        wat.push_str(&self.generate_type_conversion(&expr_type, var_type));
    
                        wat.push_str(&self.indent_str());
                        wat.push_str(&format!("local.set ${}\n", name));
                        Ok(wat)
                    } else {
                        Ok(String::new())
                    }
                }
    
                TypedStatement::DeclareMulti { declarations } => {
                    let mut wat = String::new();
                    for decl in declarations {
                        if let Some(ref val) = decl.value {
                            wat.push_str(&self.generate_expression(val)?);
    
                            // Generate type conversion if needed
                            let expr_type = self.infer_expr_type(val);
                            wat.push_str(&self.generate_type_conversion(&expr_type, &decl.var_type));
    
                            wat.push_str(&self.indent_str());
                            wat.push_str(&format!("local.set ${}\n", decl.name));
                        }
                    }
                    Ok(wat)
                }
    
                TypedStatement::Assign { name, value } => {
                    let mut wat = self.generate_expression(value)?;
    
                    // Generate type conversion if needed
                    let expr_type = self.infer_expr_type(value);
                    if let Some(var_type) = self.local_types.get(name) {
                        wat.push_str(&self.generate_type_conversion(&expr_type, var_type));
                    }
    
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("local.set ${}\n", name));
                    Ok(wat)
                }
    
                TypedStatement::ArraySet { array, index, value } => {
                    let mut wat = String::new();
                    // Load array pointer
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("local.get ${}\n", array));
                    // Load index
                    wat.push_str(&self.generate_expression(index)?);
                    // Load value
                    wat.push_str(&self.generate_expression(value)?);
                    // Call __array_set
                    wat.push_str(&self.indent_str());
                    wat.push_str("call $__array_set\n");
                    Ok(wat)
                }
    
                TypedStatement::Return { value } => {
                    if let Some(val) = value {
                        self.generate_expression(val)
                    } else {
                        Ok(format!("{}return\n", self.indent_str()))
                    }
                }
    
                TypedStatement::Call { function, args, store_in } => {
                    let mut wat = String::new();
    
                    // Arguments
                    for arg in args {
                        wat.push_str(&self.generate_expression(arg)?);
                    }
    
                    // Call
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("call ${}\n", function));
    
                    // Check if function returns void
                    let is_void = if let Some(return_type) = self.functions.get(function) {
                        *return_type == Type::Void
                    } else {
                        false
                    };
    
                    // Store result or drop (but not for void functions)
                    if let Some(var) = store_in {
                        wat.push_str(&self.indent_str());
                        wat.push_str(&format!("local.set ${}\n", var));
                    } else if !is_void {
                        // Only drop if function returns a value
                        wat.push_str(&self.indent_str());
                        wat.push_str("drop\n");
                    }
    
                    Ok(wat)
                }
    
                TypedStatement::If { condition, then, else_block } => {
                    let mut wat = String::new();
    
                    // Generate condition
                    wat.push_str(&self.generate_expression(condition)?);
    
                    // Determine if-statement type:
                    // - Plain `if`: statement-based (no expression result)
                    // - `if (result f64)`: expression-based (both branches return value)
                    let then_has_return = self.contains_return(then);
                    let else_has_return = !else_block.is_empty() && self.contains_return(else_block);
                    let use_expression_if = then_has_return && else_has_return;
    
                    // Check if then branch has value returns for explicit return generation
                    let then_has_value_return = self.contains_value_return(then);
    
                    wat.push_str(&self.indent_str());
    
                    if use_expression_if {
                        wat.push_str("if (result f64)\n");
                    } else {
                        wat.push_str("if\n");
                    }
                    self.indent += 1;
    
                    // Then block
                    for stmt in then {
                        if use_expression_if {
                            // Expression-based if: extract return values
                            match stmt {
                                TypedStatement::Return { value: Some(expr) } => {
                                    // Generate value (leave on stack for if expression)
                                    wat.push_str(&self.generate_expression(expr)?);
                                }
                                _ => {
                                    // Other statements before return
                                    wat.push_str(&self.generate_statement(stmt)?);
                                }
                            }
                        } else if !use_expression_if && then_has_value_return {
                            // Statement-based if with explicit return
                            match stmt {
                                TypedStatement::Return { value: Some(expr) } => {
                                    wat.push_str(&self.generate_expression(expr)?);
                                    wat.push_str(&self.indent_str());
                                    wat.push_str("return\n");
                                }
                                TypedStatement::Return { value: None } => {
                                    wat.push_str(&self.indent_str());
                                    wat.push_str("return\n");
                                }
                                _ => {
                                    wat.push_str(&self.generate_statement(stmt)?);
                                }
                            }
                        } else {
                            wat.push_str(&self.generate_statement(stmt)?);
                        }
                    }
    
                    self.indent -= 1;
    
                    // Only generate else if not empty
                    if !else_block.is_empty() {
                        wat.push_str(&self.indent_str());
                        wat.push_str("else\n");
                        self.indent += 1;
    
                        // Else block
                        for stmt in else_block {
                            if use_expression_if {
                                // Expression-based if: extract return values
                                match stmt {
                                    TypedStatement::Return { value: Some(expr) } => {
                                        wat.push_str(&self.generate_expression(expr)?);
                                    }
                                    _ => {
                                        wat.push_str(&self.generate_statement(stmt)?);
                                    }
                                }
                            } else {
                                wat.push_str(&self.generate_statement(stmt)?);
                            }
                        }
    
                        self.indent -= 1;
                    }
    
                    wat.push_str(&self.indent_str());
                    wat.push_str("end\n");
    
                    Ok(wat)
                }
    
                TypedStatement::While { condition, body } => {
                    let mut wat = String::new();
    
                    // Generate unique loop label
                    let label = format!("$while_loop_{}", self.loop_counter);
                    self.loop_counter += 1;
                    self.loop_labels.push(label.clone());
    
                    // Loop start
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("loop {}\n", label));
                    self.indent += 1;
    
                    // Condition
                    wat.push_str(&self.generate_expression(condition)?);
    
                    // If (condition is true, execute body)
                    wat.push_str(&self.indent_str());
                    wat.push_str("if\n");
                    self.indent += 1;
    
                    // Loop body
                    for stmt in body {
                        wat.push_str(&self.generate_statement(stmt)?);
                    }
    
                    // Continue loop
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("br {}\n", label));
    
                    self.indent -= 1;
                    wat.push_str(&self.indent_str());
                    wat.push_str("end\n");
    
                    self.indent -= 1;
                    wat.push_str(&self.indent_str());
                    wat.push_str("end\n");
    
                    self.loop_labels.pop();
    
                    Ok(wat)
                }
    
                TypedStatement::For { variable, start, end, body, .. } => {
                    let mut wat = String::new();
    
                    // Initialize loop variable
                    wat.push_str(&self.generate_expression(start)?);
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("local.set ${}\n", variable));
    
                    // Generate unique loop label
                    let label = format!("$for_loop_{}", self.loop_counter);
                    self.loop_counter += 1;
                    self.loop_labels.push(label.clone());
    
                    // Loop start
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("loop {}\n", label));
                    self.indent += 1;
    
                    // Condition: variable < end
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("local.get ${}\n", variable));
                    wat.push_str(&self.generate_expression(end)?);
                    wat.push_str(&self.indent_str());
                    wat.push_str("f64.lt\n");
    
                    // If (condition is true, execute body)
                    wat.push_str(&self.indent_str());
                    wat.push_str("if\n");
                    self.indent += 1;
    
                    // Loop body
                    for stmt in body {
                        wat.push_str(&self.generate_statement(stmt)?);
                    }
    
                    // Increment loop variable
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("local.get ${}\n", variable));
                    wat.push_str(&self.indent_str());
                    wat.push_str("f64.const 1\n");
                    wat.push_str(&self.indent_str());
                    wat.push_str("f64.add\n");
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("local.set ${}\n", variable));
    
                    // Continue loop
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("br {}\n", label));
    
                    self.indent -= 1;
                    wat.push_str(&self.indent_str());
                    wat.push_str("end\n");
    
                    self.indent -= 1;
                    wat.push_str(&self.indent_str());
                    wat.push_str("end\n");
    
                    self.loop_labels.pop();
    
                    Ok(wat)
                }
    
                TypedStatement::Break => {
                    // Branch out of current loop (br to outer end)
                    let mut wat = String::new();
                    wat.push_str(&self.indent_str());
                    wat.push_str("br 1\n"); // Exit the if and loop
                    Ok(wat)
                }
    
                TypedStatement::Continue => {
                    // Branch to loop start
                    let mut wat = String::new();
                    if let Some(label) = self.loop_labels.last() {
                        wat.push_str(&self.indent_str());
                        wat.push_str(&format!("br {}\n", label));
                    }
                    Ok(wat)
                }
    
                TypedStatement::Print { value } => {
                    // Generate code to print via WASI
                    let mut wat = String::new();
    
                    // Determine the type of value being printed
                    let expr_type = self.infer_expr_type(value);
    
                    // Generate expression
                    wat.push_str(&self.generate_expression(value)?);
    
                    // Convert to f64 for print_number (it expects f64)
                    if expr_type != Type::String {
                        // Numeric types - convert to f64 and use __wasi_print_number
                        wat.push_str(&self.generate_type_conversion(&expr_type, &Type::Float64));
                        wat.push_str(&self.indent_str());
                        wat.push_str("call $__wasi_print_number\n");
                    } else {
                        // String - use __wasi_print
                        wat.push_str(&self.indent_str());
                        wat.push_str("call $__wasi_print\n");
                    }
    
                    Ok(wat)
                }
    
                TypedStatement::Match { scrutinee, arms, result_type } => {
                    let mut wat = String::new();
    
                    // Check if this is an expression-based match (returns a value)
                    let is_expression_match = !matches!(result_type, Type::Void);
    
                    wat.push_str(&self.indent_str());
                    if is_expression_match {
                        wat.push_str(";; Match expression (returns value)\n");
                    } else {
                        wat.push_str(";; Match statement\n");
                    }
    
                    // Allocate a temporary local for the scrutinee if it's not already a variable
                    let scrutinee_local = match scrutinee {
                        TypedExpression::Variable(name) => name.clone(),
                        _ => {
                            // Generate code to evaluate scrutinee and store in temp
                            // Use the same counter scheme as extract_locals in typechecker
                            let temp_name = format!("__match_scrutinee_{}", self.match_temp_counter);
                            self.match_temp_counter += 1;
    
                            // Evaluate the scrutinee expression
                            wat.push_str(&self.generate_expression(scrutinee)?);
    
                            // Store in the temporary local
                            wat.push_str(&self.indent_str());
                            wat.push_str(&format!("local.set ${}  ;; store scrutinee\n", temp_name));
    
                            temp_name
                        }
                    };
    
                    // Create labels for each arm and end
                    let end_label = format!("$match_end_{}", self.loop_counter);
                    let arm_labels: Vec<String> = (0..arms.len())
                        .map(|i| format!("$match_arm_{}_{}", i, self.loop_counter))
                        .collect();
                    self.loop_counter += 1;
    
                    // Outer block for end (with result type if expression-based)
                    wat.push_str(&self.indent_str());
                    if is_expression_match {
                        let wasm_type = self.clara_type_to_wasm(result_type);
                        wat.push_str(&format!("(block {} (result {})\n", end_label, wasm_type));
                    } else {
                        wat.push_str(&format!("(block {}\n", end_label));
                    }
                    self.indent += 1;
    
                    // Create nested blocks for each arm (in reverse order)
                    for label in arm_labels.iter().rev() {
                        wat.push_str(&self.indent_str());
                        wat.push_str(&format!("(block {}\n", label));
                        self.indent += 1;
                    }
    
                    // Load tag and branch
                    wat.push_str(&self.indent_str());
                    wat.push_str(&format!("local.get ${}  ;; scrutinee\n", scrutinee_local));
                    wat.push_str(&self.indent_str());
                    wat.push_str("i32.load  ;; load tag\n");
                    wat.push_str(&self.indent_str());
                    wat.push_str("br_table");
                    for label in &arm_labels {
                        wat.push_str(&format!(" {}", label));
                    }
                    wat.push_str("\n");
    
                    // Close innermost block and generate each arm
                    for (i, arm) in arms.iter().enumerate() {
                        self.indent -= 1;
                        wat.push_str(&self.indent_str());
                        wat.push_str(")  ;; end block\n");
    
                        wat.push_str(&self.indent_str());
                        wat.push_str(&format!(";; Arm {}: ", i));
                        match &arm.pattern {
                            TypedPattern::EnumVariant { enum_name, variant, bindings } => {
                                wat.push_str(&format!("{}::{}\n", enum_name, variant));
    
                                // Load bindings from enum fields
                                for (j, (binding_name, binding_type)) in bindings.iter().enumerate() {
                                    let offset = 8 + j * self.field_size(&Type::from_string(binding_type));
                                    wat.push_str(&self.indent_str());
                                    wat.push_str(&format!("local.get ${}  ;; enum ptr\n", scrutinee_local));
                                    if offset > 0 {
                                        wat.push_str(&self.indent_str());
                                        wat.push_str(&format!("i32.const {}  ;; field offset\n", offset));
                                        wat.push_str(&self.indent_str());
                                        wat.push_str("i32.add\n");
                                    }
                                    wat.push_str(&self.indent_str());
                                    match binding_type.as_str() {
                                        "int32" | "i32" | "bool" => wat.push_str("i32.load\n"),
                                        "int64" | "i64" => wat.push_str("i64.load\n"),
                                        "float32" | "f32" => wat.push_str("f32.load\n"),
                                        "float64" | "f64" | "number" => wat.push_str("f64.load\n"),
                                        _ => wat.push_str("i32.load\n"), // Pointers
                                    }
                                    wat.push_str(&self.indent_str());
                                    wat.push_str(&format!("local.set ${}\n", binding_name));
                                }
                            }
                        }
    
                        // Generate arm body
                        if is_expression_match && arm.body.len() == 1 {
                            // Expression-based match: single expression that returns value
                            if let TypedStatement::Return { value: Some(expr) } = &arm.body[0] {
                                // Generate the expression (leaves value on stack)
                                wat.push_str(&self.generate_expression(expr)?);
                                // Branch to end with value on stack
                                wat.push_str(&self.indent_str());
                                wat.push_str(&format!("br {}\n", end_label));
                            } else {
                                // Not a return statement, generate normally
                                for stmt in &arm.body {
                                    wat.push_str(&self.generate_statement(stmt)?);
                                }
                                wat.push_str(&self.indent_str());
                                wat.push_str(&format!("br {}\n", end_label));
                            }
                        } else {
                            // Statement-based match or multiple statements
                            for stmt in &arm.body {
                                wat.push_str(&self.generate_statement(stmt)?);
                            }
    
                            // Branch to end
                            wat.push_str(&self.indent_str());
                            wat.push_str(&format!("br {}\n", end_label));
                        }
                    }
    
                    // Close outer block
                    self.indent -= 1;
                    wat.push_str(&self.indent_str());
                    wat.push_str(")  ;; end match\n");
    
                    Ok(wat)
                }
            }
        }
    

    /// Generate statement with postcondition checking
    ///
    /// Special handling for return statements and if-expressions that need
    /// postcondition validation before returning.
        pub fn generate_statement_with_postconditions(
            &mut self,
            stmt: &TypedStatement,
            postconditions: &[TypedContract],
            func_name: &str,
        ) -> Result<String> {
            match stmt {
                TypedStatement::Return { value } => {
                    let mut wat = String::new();
    
                    if let Some(val) = value {
                        // Optimize: if already returning $result variable, don't generate redundant get/set
                        let is_result_var = matches!(val, TypedExpression::Variable(name) if name == "result");
    
                        if !is_result_var {
                            // Set result
                            wat.push_str(&self.generate_expression(val)?);
                            wat.push_str(&self.indent_str());
                            wat.push_str("local.set $result\n");
                        }
    
                        // Check postconditions
                        for contract in postconditions {
                            wat.push_str(&self.generate_contract_check(contract, false, func_name)?);
                        }
    
                        // Return result
                        wat.push_str(&self.indent_str());
                        wat.push_str("local.get $result\n");
                    } else {
                        // void return - no postcondition check needed
                        wat.push_str(&self.indent_str());
                        wat.push_str("return\n");
                    }
    
                    Ok(wat)
                }
                TypedStatement::If { condition, then, else_block } => {
                    // Check if this is an if with returns in all branches (and we have postconditions)
                    let then_has_return = self.contains_return(then);
                    let else_has_return = !else_block.is_empty() && self.contains_return(else_block);
    
                    if then_has_return && else_has_return {
                        // Both branches return - generate as expression form
                        let mut wat = String::new();
    
                        // Generate condition
                        wat.push_str(&self.generate_expression(condition)?);
    
                        wat.push_str(&self.indent_str());
                        wat.push_str("if (result f64)\n");
                        self.indent += 1;
    
                        // Then block - extract return value
                        for stmt in then {
                            if let TypedStatement::Return { value: Some(expr) } = stmt {
                                wat.push_str(&self.generate_expression(expr)?);
                            }
                        }
    
                        self.indent -= 1;
                        wat.push_str(&self.indent_str());
                        wat.push_str("else\n");
                        self.indent += 1;
    
                        // Else block - extract return value
                        for stmt in else_block {
                            if let TypedStatement::Return { value: Some(expr) } = stmt {
                                wat.push_str(&self.generate_expression(expr)?);
                            }
                        }
    
                        self.indent -= 1;
                        wat.push_str(&self.indent_str());
                        wat.push_str("end\n");
    
                        // Store result, check postconditions, return
                        wat.push_str(&self.indent_str());
                        wat.push_str("local.set $result\n");
    
                        for contract in postconditions {
                            wat.push_str(&self.generate_contract_check(contract, false, func_name)?);
                        }
    
                        wat.push_str(&self.indent_str());
                        wat.push_str("local.get $result\n");
    
                        Ok(wat)
                    } else {
                        // Regular if statement
                        self.generate_statement(stmt)
                    }
                }
                _ => self.generate_statement(stmt),
            }
        }
    
}
