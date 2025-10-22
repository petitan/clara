//! Design by Contract runtime checking
//!
//! This module generates WebAssembly code for precondition and postcondition validation.
//! Contracts are checked at runtime (when enabled) and violations trigger program termination.
//!
//! ## Contract Modes
//!
//! - **Off**: No contract checking (0% overhead)
//! - **Entry**: Only preconditions at entry points (5-10% overhead)
//! - **All**: All contracts including postconditions (20-35% overhead)

use super::CodeGenerator;
use crate::ast::*;
use anyhow::Result;

impl<'a> CodeGenerator<'a> {
    /// Generate WebAssembly code to check a contract (precondition or postcondition)
    ///
    /// Contracts are checked by inverting the condition and triggering a violation
    /// if the inverted condition is true. Example:
    /// - Contract: `x > 0`
    /// - Check: `if (x <= 0) then violation`
    ///
    /// # Violation Behavior
    ///
    /// 1. Calls `$__contract_violation(error_type=100, func_id, contract_type)`
    /// 2. Executes `unreachable` instruction (program termination)
    /// 3. If audit trail enabled (R7), logs successful contract checks
    ///
    /// # Arguments
    ///
    /// * `contract` - The contract to check
    /// * `is_precondition` - true for preconditions, false for postconditions
    /// * `func_name` - Name of the function for audit logging
    ///
    /// # Returns
    ///
    /// WAT code for contract validation
    pub fn generate_contract_check(&mut self, contract: &TypedContract, is_precondition: bool, func_name: &str) -> Result<String> {
        let mut wat = String::new();

        // Add comment describing the contract
        wat.push_str(&self.indent_str());
        let label = if is_precondition { "PRECONDITION" } else { "POSTCONDITION" };
        wat.push_str(&format!(";; {}: {}\n", label, self.expr_to_string(&contract.condition)));

        // Generate inverted condition (check for violation)
        // If condition is "x > 0", we check "x <= 0" for violation
        wat.push_str(&self.generate_inverted_condition(&contract.condition)?);

        // If violation condition is true, log error and crash
        wat.push_str(&self.indent_str());
        wat.push_str("if\n");
        self.indent += 1;

        // NEW: Log detailed error before crash
        wat.push_str(&self.indent_str());
        wat.push_str(";; Log contract violation details\n");

        // Error type: 100 = contract violation
        wat.push_str(&self.indent_str());
        wat.push_str("i32.const 100\n");

        // Function ID
        if let Some(&func_id) = self.function_id_map.get(func_name) {
            wat.push_str(&self.indent_str());
            wat.push_str(&format!("i32.const {}  ;; func_id: {}\n", func_id, func_name));
        } else {
            wat.push_str(&self.indent_str());
            wat.push_str("i32.const -1  ;; unknown func\n");
        }

        // Contract type: 0 = precondition, 1 = postcondition
        wat.push_str(&self.indent_str());
        wat.push_str(&format!("i32.const {}  ;; {}\n",
            if is_precondition { 0 } else { 1 },
            if is_precondition { "PRECONDITION" } else { "POSTCONDITION" }
        ));

        wat.push_str(&self.indent_str());
        wat.push_str("call $__contract_violation\n");

        // Then crash
        wat.push_str(&self.indent_str());
        if let Some(ref msg) = contract.message {
            wat.push_str(&format!("unreachable  ;; Contract violation: {}\n", msg));
        } else {
            wat.push_str("unreachable  ;; Contract violation\n");
        }

        self.indent -= 1;
        wat.push_str(&self.indent_str());
        wat.push_str("end\n");

        // R7: Audit logging (if enabled)
        if self.enable_audit {
            if let Some(&func_id) = self.function_id_map.get(func_name) {
                let audit_type = if is_precondition { 2 } else { 3 }; // PRECOND=2, POSTCOND=3
                wat.push_str(&self.indent_str());
                wat.push_str(&format!(";; Audit: log {} check (func_id={}, status=OK)\n",
                    if is_precondition { "precondition" } else { "postcondition" }, func_id));

                // Call __audit_log(type, func_id, status=OK)
                wat.push_str(&self.indent_str());
                wat.push_str(&format!("i32.const {}  ;; type\n", audit_type));
                wat.push_str(&self.indent_str());
                wat.push_str(&format!("i32.const {}  ;; func_id\n", func_id));
                wat.push_str(&self.indent_str());
                wat.push_str("i32.const 0  ;; status=OK\n");
                wat.push_str(&self.indent_str());
                wat.push_str("call $__audit_log\n");
            }
        }

        Ok(wat)
    }

    /// Convert expression to human-readable string for comments
    ///
    /// Used to generate descriptive comments in contract checking code.
    ///
    /// # Arguments
    ///
    /// * `expr` - The expression to convert
    ///
    /// # Returns
    ///
    /// Human-readable string representation
    ///
    /// # Examples
    ///
    /// - `Variable("x")` → `"x"`
    /// - `Number(5.0)` → `"5"`
    /// - `BinaryOp(Greater, x, 0)` → `"x > 0"`
    /// - `Call("max", [a, b])` → `"max(a, b)"`
    pub fn expr_to_string(&self, expr: &TypedExpression) -> String {
        match expr {
            TypedExpression::Number(n) => n.to_string(),
            TypedExpression::Bool(b) => b.to_string(),
            TypedExpression::Variable(name) => name.clone(),
            TypedExpression::UnaryOp { operation: _, operand } => {
                format!("not {}", self.expr_to_string(operand))
            }
            TypedExpression::BinaryOp { operation, left, right } => {
                let op_str = match operation {
                    BinaryOperation::Add => "+",
                    BinaryOperation::Subtract => "-",
                    BinaryOperation::Multiply => "*",
                    BinaryOperation::Divide => "/",
                    BinaryOperation::Modulo => "%",
                    BinaryOperation::Equal => "==",
                    BinaryOperation::NotEqual => "!=",
                    BinaryOperation::Greater => ">",
                    BinaryOperation::Less => "<",
                    BinaryOperation::GreaterEqual => ">=",
                    BinaryOperation::LessEqual => "<=",
                    BinaryOperation::And => "and",
                    BinaryOperation::Or => "or",
                };
                format!("{} {} {}", self.expr_to_string(left), op_str, self.expr_to_string(right))
            }
            TypedExpression::Call { function, args } => {
                let args_str = args.iter()
                    .map(|a| self.expr_to_string(a))
                    .collect::<Vec<_>>()
                    .join(", ");
                format!("{}({})", function, args_str)
            }
            TypedExpression::StringLiteral(s) => format!("\"{}\"", s),
            TypedExpression::ArrayLiteral { elements, .. } => {
                let elems_str = elements.iter()
                    .map(|e| self.expr_to_string(e))
                    .collect::<Vec<_>>()
                    .join(", ");
                format!("[{}]", elems_str)
            }
            TypedExpression::ArrayIndex { array, index, .. } => {
                format!("{}[{}]", self.expr_to_string(array), self.expr_to_string(index))
            }
            TypedExpression::ArrayNew { length, .. } => {
                format!("new array[{}]", self.expr_to_string(length))
            }
            TypedExpression::StructLiteral { struct_name, fields, .. } => {
                let fields_str = fields.iter()
                    .map(|(name, expr)| format!("{}: {}", name, self.expr_to_string(expr)))
                    .collect::<Vec<_>>()
                    .join(", ");
                format!("{} {{ {} }}", struct_name, fields_str)
            }
            TypedExpression::FieldAccess { object, field, .. } => {
                format!("{}.{}", self.expr_to_string(object), field)
            }
            TypedExpression::EnumVariant { enum_name, variant, .. } => {
                format!("{}::{}", enum_name, variant)
            }
            TypedExpression::ExternalCall { module, function, .. } => {
                format!("{}::{}", module, function)
            }
            TypedExpression::Move { variable, .. } => {
                format!("move {}", variable)
            }
            TypedExpression::Borrow { variable, mutable, .. } => {
                if *mutable {
                    format!("&mut {}", variable)
                } else {
                    format!("&{}", variable)
                }
            }
        }
    }

    /// Generate inverted condition for contract violation checking
    ///
    /// Inverts a boolean expression to check for violations. If the original
    /// condition should be true, we check for when it's false.
    ///
    /// # Inversion Rules
    ///
    /// - `x > 0` → `x <= 0`
    /// - `x == y` → `x != y`
    /// - `not a` → `a` (double negation)
    /// - Complex expressions → wrap with `i32.eqz`
    ///
    /// # Optimization
    ///
    /// For simple comparison operations with variable/literal operands,
    /// directly inverts the comparison operator. For complex expressions,
    /// falls back to `i32.eqz` (logical NOT).
    ///
    /// # Arguments
    ///
    /// * `expr` - The condition to invert
    ///
    /// # Returns
    ///
    /// WAT code that evaluates to 1 (true) when the original condition is violated
    pub fn generate_inverted_condition(&mut self, expr: &TypedExpression) -> Result<String> {
        match expr {
            // For comparison operations, invert only if both operands are simple
            TypedExpression::BinaryOp { operation, left, right } => {
                // Check if both operands are simple (Variable, Number, or Bool)
                let left_simple = matches!(**left, TypedExpression::Variable(_) | TypedExpression::Number(_) | TypedExpression::Bool(_));
                let right_simple = matches!(**right, TypedExpression::Variable(_) | TypedExpression::Number(_) | TypedExpression::Bool(_));

                if left_simple && right_simple {
                    if let Some(inverted_op) = operation.invert() {
                        let mut wat = String::new();

                        // Determine the type of the left operand to generate type-specific WAT
                        let left_type = self.infer_expr_type(left);

                        // Generate left expression
                        wat.push_str(&self.generate_expression(left)?);

                        // Generate right expression with type coercion for literals
                        if let TypedExpression::Number(n) = **right {
                            wat.push_str(&self.indent_str());
                            match left_type {
                                Type::Int32 => wat.push_str(&format!("i32.const {}\n", n as i32)),
                                Type::Int64 => wat.push_str(&format!("i64.const {}\n", n as i64)),
                                Type::Float32 => wat.push_str(&format!("f32.const {}\n", n)),
                                _ => wat.push_str(&format!("f64.const {}\n", n)),
                            }
                        } else {
                            wat.push_str(&self.generate_expression(right)?);
                        }

                        wat.push_str(&self.indent_str());

                        let wasm_instr = match left_type {
                            Type::Int32 => match inverted_op {
                                BinaryOperation::Equal => "i32.eq",
                                BinaryOperation::NotEqual => "i32.ne",
                                BinaryOperation::Greater => "i32.gt_s",
                                BinaryOperation::Less => "i32.lt_s",
                                BinaryOperation::GreaterEqual => "i32.ge_s",
                                BinaryOperation::LessEqual => "i32.le_s",
                                _ => inverted_op.to_wasm(),
                            },
                            Type::Int64 => match inverted_op {
                                BinaryOperation::Equal => "i64.eq",
                                BinaryOperation::NotEqual => "i64.ne",
                                BinaryOperation::Greater => "i64.gt_s",
                                BinaryOperation::Less => "i64.lt_s",
                                BinaryOperation::GreaterEqual => "i64.ge_s",
                                BinaryOperation::LessEqual => "i64.le_s",
                                _ => inverted_op.to_wasm(),
                            },
                            Type::Float32 => match inverted_op {
                                BinaryOperation::Equal => "f32.eq",
                                BinaryOperation::NotEqual => "f32.ne",
                                BinaryOperation::Greater => "f32.gt",
                                BinaryOperation::Less => "f32.lt",
                                BinaryOperation::GreaterEqual => "f32.ge",
                                BinaryOperation::LessEqual => "f32.le",
                                _ => inverted_op.to_wasm(),
                            },
                            _ => inverted_op.to_wasm(), // f64 default
                        };

                        wat.push_str(&format!("{}\n", wasm_instr));
                        return Ok(wat);
                    }
                }

                // Complex expression or can't invert, use i32.eqz fallback
                let mut wat = self.generate_expression(expr)?;
                wat.push_str(&self.indent_str());
                wat.push_str("i32.eqz\n");
                Ok(wat)
            }
            // For NOT operation, just return the operand (double negation)
            TypedExpression::UnaryOp { operation, operand } if *operation == UnaryOperation::Not => {
                self.generate_expression(operand)
            }
            // For other expressions, use i32.eqz to negate
            _ => {
                let mut wat = self.generate_expression(expr)?;
                wat.push_str(&self.indent_str());
                wat.push_str("i32.eqz\n");
                Ok(wat)
            }
        }
    }
}
