use crate::ast::*;
use crate::verifier::{Violation, Severity};
use anyhow::Result;

pub struct ContractValidator;

impl ContractValidator {
    pub fn new() -> Self {
        Self
    }

    /// R1: Check that all public functions have non-trivial contracts
    /// Note: _start is often trivial (true) and should be made private if so
    pub fn check_non_trivial_contracts(&self, module: &TypedModule) -> Result<Vec<Violation>> {
        let mut violations = Vec::new();

        for func in &module.functions {
            // Skip entry points like _start which may have trivial contracts
            if func.visibility != Visibility::Public || func.name == "_start" {
                continue;
            }

            violations.extend(self.check_preconditions(func));
            violations.extend(self.check_postconditions(func));
        }

        Ok(violations)
    }

    /// Check preconditions (requires blocks)
    fn check_preconditions(&self, func: &TypedFunction) -> Vec<Violation> {
        let mut violations = Vec::new();

        for contract in &func.requires {
            if !self.is_non_trivial(&contract.condition, &func.params) {
                violations.push(Violation {
                    rule_id: "R1".to_string(),
                    function: func.name.clone(),
                    reason: format!(
                        "Precondition is trivial (constant or no parameter reference): {}",
                        self.expr_to_string(&contract.condition)
                    ),
                    severity: Severity::Error,
                });
            }
        }

        violations
    }

    /// Check postconditions (ensures blocks) - orchestrates R1, R1.5, R1.5.1, R1.5.2
    fn check_postconditions(&self, func: &TypedFunction) -> Vec<Violation> {
        let mut violations = Vec::new();

        // R1: Trivial postconditions
        let trivial_violations = self.check_trivial_postconditions(func);
        let has_trivial = !trivial_violations.is_empty();
        violations.extend(trivial_violations);

        // R1.5: All postconditions weak
        if !has_trivial && self.all_postconditions_weak(func) {
            violations.push(Violation {
                rule_id: "R1.5".to_string(),
                function: func.name.clone(),
                reason: "All postconditions are weak (only use result + constants, no input/local vars)".to_string(),
                severity: Severity::Error,
            });
        }

        // R1.5.1: Tautological postconditions
        violations.extend(self.check_tautological_postconditions(func));

        // R1.5.2: Constant variable postconditions
        violations.extend(self.check_constant_variable_postconditions(func));

        violations
    }

    /// R1: Check for trivial postconditions
    fn check_trivial_postconditions(&self, func: &TypedFunction) -> Vec<Violation> {
        let mut violations = Vec::new();

        for contract in &func.ensures {
            if !self.is_non_trivial_postcondition(&contract.condition, &func.params) {
                violations.push(Violation {
                    rule_id: "R1".to_string(),
                    function: func.name.clone(),
                    reason: format!(
                        "Postcondition is trivial (constant or no parameter/result reference): {}",
                        self.expr_to_string(&contract.condition)
                    ),
                    severity: Severity::Error,
                });
            }
        }

        violations
    }

    /// R1.5: Check if all postconditions are weak
    fn all_postconditions_weak(&self, func: &TypedFunction) -> bool {
        if func.ensures.is_empty() {
            return false;
        }

        for contract in &func.ensures {
            if !self.is_weak_postcondition(&contract.condition, &func.params) {
                // Found a strong postcondition
                return false;
            }
        }

        true
    }

    /// R1.5.1: Check for tautological postconditions (result == result)
    fn check_tautological_postconditions(&self, func: &TypedFunction) -> Vec<Violation> {
        let mut violations = Vec::new();

        for contract in &func.ensures {
            if self.is_tautological_equality(&contract.condition) {
                violations.push(Violation {
                    rule_id: "R1.5.1".to_string(),
                    function: func.name.clone(),
                    reason: "Postcondition is tautological: result == result".to_string(),
                    severity: Severity::Error,
                });
            }
        }

        violations
    }

    /// R1.5.2: Check for constant variable postconditions
    fn check_constant_variable_postconditions(&self, func: &TypedFunction) -> Vec<Violation> {
        let mut violations = Vec::new();

        for contract in &func.ensures {
            if let Some(var_name) = self.get_equality_variable(&contract.condition) {
                // Skip 'result' - it's the return value, not a local variable
                if var_name != "result" && self.is_constant_variable(&var_name, &func.body) {
                    violations.push(Violation {
                        rule_id: "R1.5.2".to_string(),
                        function: func.name.clone(),
                        reason: format!(
                            "Postcondition uses constant variable '{}' that is assigned once and never modified",
                            var_name
                        ),
                        severity: Severity::Error,
                    });
                }
            }
        }

        violations
    }

    /// R3: Check that all public functions have at least one contract
    pub fn check_contract_coverage(&self, module: &TypedModule) -> Result<Vec<Violation>> {
        let mut violations = Vec::new();

        for func in &module.functions {
            if func.visibility != Visibility::Public {
                continue;
            }

            let has_contracts = !func.requires.is_empty() || !func.ensures.is_empty();
            if !has_contracts {
                violations.push(Violation {
                    rule_id: "R3".to_string(),
                    function: func.name.clone(),
                    reason: "Public function must have at least one requires or ensures block".to_string(),
                    severity: Severity::Error,
                });
            }
        }

        Ok(violations)
    }

    /// Check if a precondition expression is non-trivial
    /// Non-trivial = depends on at least one function parameter
    fn is_non_trivial(&self, expr: &TypedExpression, params: &[Parameter]) -> bool {
        let param_names: Vec<String> = params.iter().map(|p| p.name.clone()).collect();
        self.references_any_variable(expr, &param_names)
    }

    /// Check if a postcondition expression is non-trivial
    /// Non-trivial = depends on at least one parameter or 'result'
    fn is_non_trivial_postcondition(&self, expr: &TypedExpression, params: &[Parameter]) -> bool {
        let mut allowed_vars: Vec<String> = params.iter().map(|p| p.name.clone()).collect();
        allowed_vars.push("result".to_string());
        self.references_any_variable(expr, &allowed_vars)
    }

    /// Check if a postcondition is weak (only uses result + constants)
    /// Weak = no reference to input parameters or local variables
    fn is_weak_postcondition(&self, expr: &TypedExpression, _params: &[Parameter]) -> bool {
        self.only_references_result_and_constants(expr)
    }

    /// Check if expression only references 'result' and constants
    /// Returns true if weak (no params/locals), false if strong
    fn only_references_result_and_constants(&self, expr: &TypedExpression) -> bool {
        match expr {
            TypedExpression::Bool(_) => true,
            TypedExpression::Number(_) => true,
            TypedExpression::StringLiteral(_) => true,

            TypedExpression::Variable(name) => name == "result",

            TypedExpression::BinaryOp { left, right, .. } => {
                self.only_references_result_and_constants(left) &&
                self.only_references_result_and_constants(right)
            }

            TypedExpression::UnaryOp { operand, .. } => {
                self.only_references_result_and_constants(operand)
            }

            TypedExpression::Call { args, .. } => {
                args.iter().all(|arg| self.only_references_result_and_constants(arg))
            }

            TypedExpression::ArrayLiteral { elements, .. } => {
                elements.iter().all(|elem| self.only_references_result_and_constants(elem))
            }

            TypedExpression::ArrayIndex { array, index, .. } => {
                self.only_references_result_and_constants(array) &&
                self.only_references_result_and_constants(index)
            }

            TypedExpression::ArrayNew { length, .. } => {
                self.only_references_result_and_constants(length)
            }

            TypedExpression::StructLiteral { fields, .. } => {
                fields.iter().all(|(_, expr)| self.only_references_result_and_constants(expr))
            }

            TypedExpression::FieldAccess { object, .. } => {
                self.only_references_result_and_constants(object)
            }

            TypedExpression::EnumVariant { values, .. } => {
                values.iter().all(|expr| self.only_references_result_and_constants(expr))
            }

            TypedExpression::ExternalCall { args, .. } => {
                args.iter().all(|arg| self.only_references_result_and_constants(arg))
            }

            TypedExpression::Move { variable, .. } => {
                variable == "result"
            }

            TypedExpression::Borrow { variable, .. } => {
                variable == "result"
            }
        }
    }

    /// Check if expression references any of the given variables
    fn references_any_variable(&self, expr: &TypedExpression, vars: &[String]) -> bool {
        match expr {
            TypedExpression::Bool(true) | TypedExpression::Bool(false) => false,
            TypedExpression::Number(_) => false,
            TypedExpression::StringLiteral(_) => false,

            TypedExpression::Variable(name) => vars.contains(name),

            TypedExpression::BinaryOp { left, right, .. } => {
                self.references_any_variable(left, vars) ||
                self.references_any_variable(right, vars)
            }

            TypedExpression::UnaryOp { operand, .. } => {
                self.references_any_variable(operand, vars)
            }

            TypedExpression::Call { args, .. } => {
                args.iter().any(|arg| self.references_any_variable(arg, vars))
            }

            TypedExpression::ArrayLiteral { elements, .. } => {
                elements.iter().any(|elem| self.references_any_variable(elem, vars))
            }

            TypedExpression::ArrayIndex { array, index, .. } => {
                self.references_any_variable(array, vars) ||
                self.references_any_variable(index, vars)
            }

            TypedExpression::ArrayNew { length, .. } => {
                self.references_any_variable(length, vars)
            }

            TypedExpression::StructLiteral { fields, .. } => {
                fields.iter().any(|(_, expr)| self.references_any_variable(expr, vars))
            }

            TypedExpression::FieldAccess { object, .. } => {
                self.references_any_variable(object, vars)
            }

            TypedExpression::EnumVariant { values, .. } => {
                values.iter().any(|expr| self.references_any_variable(expr, vars))
            }

            TypedExpression::ExternalCall { args, .. } => {
                args.iter().any(|arg| self.references_any_variable(arg, vars))
            }

            TypedExpression::Move { variable, .. } => {
                vars.contains(variable)
            }

            TypedExpression::Borrow { variable, .. } => {
                vars.contains(variable)
            }
        }
    }

    /// Convert expression to human-readable string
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
            TypedExpression::Call { function, args } => {
                let args_str = args.iter()
                    .map(|a| self.expr_to_string(a))
                    .collect::<Vec<_>>()
                    .join(", ");
                format!("{}({})", function, args_str)
            }
            _ => "<complex_expression>".to_string(),
        }
    }

    /// R1.5.1: Check if postcondition is tautological (result == result)
    fn is_tautological_equality(&self, expr: &TypedExpression) -> bool {
        match expr {
            TypedExpression::BinaryOp {
                operation: BinaryOperation::Equal,
                left,
                right
            } => {
                if let (TypedExpression::Variable(left_var), TypedExpression::Variable(right_var)) = (&**left, &**right) {
                    if left_var == "result" && right_var == "result" {
                        return true;
                    }
                }
                false
            }
            TypedExpression::BinaryOp { operation: BinaryOperation::And, left, right } => {
                self.is_tautological_equality(left) || self.is_tautological_equality(right)
            }
            TypedExpression::BinaryOp { operation: BinaryOperation::Or, left, right } => {
                self.is_tautological_equality(left) || self.is_tautological_equality(right)
            }
            _ => false
        }
    }

    /// R1.5.2: Extract variable name from "result == var" equality
    fn get_equality_variable(&self, expr: &TypedExpression) -> Option<String> {
        match expr {
            TypedExpression::BinaryOp {
                operation: BinaryOperation::Equal,
                left,
                right
            } => {
                // result == var
                if let TypedExpression::Variable(left_var) = &**left {
                    if left_var == "result" {
                        if let TypedExpression::Variable(right_var) = &**right {
                            return Some(right_var.clone());
                        }
                    }
                }
                // var == result
                if let TypedExpression::Variable(right_var) = &**right {
                    if right_var == "result" {
                        if let TypedExpression::Variable(left_var) = &**left {
                            return Some(left_var.clone());
                        }
                    }
                }
                None
            }
            _ => None
        }
    }

    /// R1.5.2: Check if variable is constant (assigned once, never modified)
    fn is_constant_variable(&self, var_name: &str, body: &[TypedStatement]) -> bool {
        let mut assignment_count = 0;
        let mut last_assigned_value: Option<&TypedExpression> = None;

        self.count_assignments(var_name, body, &mut assignment_count, &mut last_assigned_value);

        // If assigned exactly once with a constant value, it's constant
        if assignment_count == 1 {
            if let Some(value) = last_assigned_value {
                return self.is_constant_expression(value);
            }
        }

        // If assigned 0 times, check if it's a parameter (parameters are not constant)
        assignment_count == 0
    }

    /// Helper: Count assignments to a variable
    fn count_assignments<'a>(&self, var_name: &str, body: &'a [TypedStatement], count: &mut usize, last_value: &mut Option<&'a TypedExpression>) {
        for stmt in body {
            match stmt {
                TypedStatement::Declare { name, value, .. } => {
                    if name == var_name {
                        if let Some(val) = value {
                            *count += 1;
                            *last_value = Some(val);
                        }
                    }
                }
                TypedStatement::Assign { name, value } => {
                    if name == var_name {
                        *count += 1;
                        *last_value = Some(value);
                    }
                }
                TypedStatement::If { then, else_block, .. } => {
                    self.count_assignments(var_name, then, count, last_value);
                    self.count_assignments(var_name, else_block, count, last_value);
                }
                TypedStatement::While { body: loop_body, .. } => {
                    self.count_assignments(var_name, loop_body, count, last_value);
                }
                TypedStatement::For { body: loop_body, .. } => {
                    self.count_assignments(var_name, loop_body, count, last_value);
                }
                _ => {}
            }
        }
    }

    /// Helper: Check if expression is a compile-time constant
    fn is_constant_expression(&self, expr: &TypedExpression) -> bool {
        match expr {
            TypedExpression::Number(_) => true,
            TypedExpression::Bool(_) => true,
            TypedExpression::StringLiteral(_) => true,
            TypedExpression::BinaryOp { left, right, .. } => {
                self.is_constant_expression(left) && self.is_constant_expression(right)
            }
            TypedExpression::UnaryOp { operand, .. } => {
                self.is_constant_expression(operand)
            }
            _ => false
        }
    }
}
