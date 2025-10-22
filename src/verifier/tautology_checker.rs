use crate::ast::*;
use crate::verifier::{Violation, Severity};
use anyhow::Result;

pub struct TautologyChecker;

impl TautologyChecker {
    pub fn new() -> Self {
        Self
    }

    /// R6: Detect tautologies in contract conditions
    pub fn detect_tautologies(&self, module: &TypedModule) -> Result<Vec<Violation>> {
        let mut violations = Vec::new();

        for func in &module.functions {
            // Only check public functions, skip entry points like _start
            if func.visibility != Visibility::Public || func.name == "_start" {
                continue;
            }

            // Check requires
            for contract in &func.requires {
                if self.is_tautology(&contract.condition) {
                    violations.push(Violation {
                        rule_id: "R6".to_string(),
                        function: func.name.clone(),
                        reason: format!(
                            "Precondition is tautological (always true/false or constant): {}",
                            self.expr_to_string(&contract.condition)
                        ),
                        severity: Severity::Error,
                    });
                }
            }

            // Check ensures
            for contract in &func.ensures {
                if self.is_tautology(&contract.condition) {
                    violations.push(Violation {
                        rule_id: "R6".to_string(),
                        function: func.name.clone(),
                        reason: format!(
                            "Postcondition is tautological (always true/false or constant): {}",
                            self.expr_to_string(&contract.condition)
                        ),
                        severity: Severity::Error,
                    });
                }
            }
        }

        Ok(violations)
    }

    /// Check if an expression is a tautology
    fn is_tautology(&self, expr: &TypedExpression) -> bool {
        match expr {
            // Literal true/false are tautologies
            TypedExpression::Bool(true) | TypedExpression::Bool(false) => true,

            // x == x, x <= x, x >= x patterns
            TypedExpression::BinaryOp { operation, left, right } => {
                match operation {
                    BinaryOperation::Equal |
                    BinaryOperation::LessEqual |
                    BinaryOperation::GreaterEqual => {
                        if self.expressions_equal(left, right) {
                            return true;
                        }
                    }
                    _ => {}
                }

                // Constant-only expressions are tautological
                self.is_constant_only(expr)
            }

            // Any other constant-only expression is tautological
            _ => self.is_constant_only(expr),
        }
    }

    /// Check if two expressions are structurally equal
    fn expressions_equal(&self, left: &TypedExpression, right: &TypedExpression) -> bool {
        match (left, right) {
            (TypedExpression::Number(a), TypedExpression::Number(b)) => (a - b).abs() < f64::EPSILON,
            (TypedExpression::Bool(a), TypedExpression::Bool(b)) => a == b,
            (TypedExpression::Variable(a), TypedExpression::Variable(b)) => a == b,
            (TypedExpression::StringLiteral(a), TypedExpression::StringLiteral(b)) => a == b,

            (
                TypedExpression::BinaryOp { operation: op1, left: l1, right: r1 },
                TypedExpression::BinaryOp { operation: op2, left: l2, right: r2 },
            ) => {
                op1 == op2 &&
                self.expressions_equal(l1, l2) &&
                self.expressions_equal(r1, r2)
            }

            (
                TypedExpression::UnaryOp { operation: op1, operand: o1 },
                TypedExpression::UnaryOp { operation: op2, operand: o2 },
            ) => {
                op1 == op2 && self.expressions_equal(o1, o2)
            }

            _ => false,
        }
    }

    /// Check if expression contains only constants (no variables)
    fn is_constant_only(&self, expr: &TypedExpression) -> bool {
        match expr {
            TypedExpression::Number(_) => true,
            TypedExpression::Bool(_) => true,
            TypedExpression::StringLiteral(_) => true,

            TypedExpression::Variable(_) => false,

            TypedExpression::BinaryOp { left, right, .. } => {
                self.is_constant_only(left) && self.is_constant_only(right)
            }

            TypedExpression::UnaryOp { operand, .. } => {
                self.is_constant_only(operand)
            }

            TypedExpression::Call { .. } => false, // Function calls are not constant

            TypedExpression::ArrayLiteral { elements, .. } => {
                elements.iter().all(|e| self.is_constant_only(e))
            }

            TypedExpression::ArrayIndex { .. } => false,
            TypedExpression::ArrayNew { .. } => false,

            TypedExpression::StructLiteral { fields, .. } => {
                fields.iter().all(|(_, expr)| self.is_constant_only(expr))
            }

            TypedExpression::FieldAccess { .. } => false,

            TypedExpression::EnumVariant { values, .. } => {
                values.iter().all(|expr| self.is_constant_only(expr))
            }

            TypedExpression::ExternalCall { .. } => false, // External calls are not constant

            TypedExpression::Move { .. } => false, // Move operations are not constant

            TypedExpression::Borrow { .. } => false, // Borrow operations are not constant
        }
    }

    /// Convert expression to string for error messages
    fn expr_to_string(&self, expr: &TypedExpression) -> String {
        match expr {
            TypedExpression::Number(n) => n.to_string(),
            TypedExpression::Bool(b) => b.to_string(),
            TypedExpression::StringLiteral(s) => format!("\"{}\"", s),
            TypedExpression::Variable(name) => name.clone(),
            TypedExpression::BinaryOp { operation, left, right } => {
                let op_str = match operation {
                    BinaryOperation::Equal => "==",
                    BinaryOperation::NotEqual => "!=",
                    BinaryOperation::Greater => ">",
                    BinaryOperation::Less => "<",
                    BinaryOperation::GreaterEqual => ">=",
                    BinaryOperation::LessEqual => "<=",
                    BinaryOperation::And => "and",
                    BinaryOperation::Or => "or",
                    BinaryOperation::Add => "+",
                    BinaryOperation::Subtract => "-",
                    BinaryOperation::Multiply => "*",
                    BinaryOperation::Divide => "/",
                    BinaryOperation::Modulo => "%",
                };
                format!("({} {} {})", self.expr_to_string(left), op_str, self.expr_to_string(right))
            }
            TypedExpression::UnaryOp { operation, operand } => {
                let op_str = match operation {
                    UnaryOperation::Not => "not",
                };
                format!("({} {})", op_str, self.expr_to_string(operand))
            }
            _ => "<complex_expression>".to_string(),
        }
    }
}
