/// Range Analysis Framework - Compile-time value range tracking
///
/// This module implements interval analysis to determine the possible range
/// of values for integer expressions at compile time. When we can prove
/// that an operation cannot overflow, we can skip runtime overflow checks.

use crate::ast::types::{
    BinaryOperation, TypedExpression, TypedFunction, TypedStatement,
};
use std::collections::HashMap;

/// Represents the range of possible values for an integer expression
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ValueRange {
    /// Exact constant value
    Constant(i64),

    /// Range from min to max (inclusive)
    Range { min: i64, max: i64 },

    /// Unknown/unbounded range
    Unknown,
}

impl ValueRange {
    /// Create a constant range
    pub fn constant(val: i64) -> Self {
        ValueRange::Constant(val)
    }

    /// Create a range
    pub fn range(min: i64, max: i64) -> Self {
        if min == max {
            ValueRange::Constant(min)
        } else {
            ValueRange::Range { min, max }
        }
    }

    /// Create an unknown range
    pub fn unknown() -> Self {
        ValueRange::Unknown
    }

    /// Get the minimum possible value
    pub fn min(&self) -> Option<i64> {
        match self {
            ValueRange::Constant(v) => Some(*v),
            ValueRange::Range { min, .. } => Some(*min),
            ValueRange::Unknown => None,
        }
    }

    /// Get the maximum possible value
    pub fn max(&self) -> Option<i64> {
        match self {
            ValueRange::Constant(v) => Some(*v),
            ValueRange::Range { max, .. } => Some(*max),
            ValueRange::Unknown => None,
        }
    }

    /// Check if addition with another range can overflow for i32
    pub fn can_add_overflow_i32(&self, other: &ValueRange) -> bool {
        match (self.min(), self.max(), other.min(), other.max()) {
            (Some(a_min), Some(a_max), Some(b_min), Some(b_max)) => {
                // Check if addition can overflow i32 bounds
                let sum_min = a_min.saturating_add(b_min);
                let sum_max = a_max.saturating_add(b_max);
                sum_min < i32::MIN as i64 || sum_max > i32::MAX as i64
            }
            _ => true, // Unknown range, assume overflow possible
        }
    }

    /// Check if subtraction with another range can overflow for i32
    pub fn can_sub_overflow_i32(&self, other: &ValueRange) -> bool {
        match (self.min(), self.max(), other.min(), other.max()) {
            (Some(a_min), Some(a_max), Some(b_min), Some(b_max)) => {
                // Check if subtraction can underflow/overflow i32 bounds
                let diff_min = a_min.saturating_sub(b_max);
                let diff_max = a_max.saturating_sub(b_min);
                diff_min < i32::MIN as i64 || diff_max > i32::MAX as i64
            }
            _ => true,
        }
    }

    /// Check if multiplication with another range can overflow for i32
    pub fn can_mul_overflow_i32(&self, other: &ValueRange) -> bool {
        match (self.min(), self.max(), other.min(), other.max()) {
            (Some(a_min), Some(a_max), Some(b_min), Some(b_max)) => {
                // Check all combinations (considering negative numbers)
                let products = [
                    a_min.saturating_mul(b_min),
                    a_min.saturating_mul(b_max),
                    a_max.saturating_mul(b_min),
                    a_max.saturating_mul(b_max),
                ];

                let min_product = products.iter().min()
                    .expect("products array always contains 4 elements");
                let max_product = products.iter().max()
                    .expect("products array always contains 4 elements");

                *min_product < i32::MIN as i64 || *max_product > i32::MAX as i64
            }
            _ => true,
        }
    }

    /// Compute the range after adding two ranges
    pub fn add(&self, other: &ValueRange) -> ValueRange {
        match (self, other) {
            (ValueRange::Constant(a), ValueRange::Constant(b)) => {
                ValueRange::Constant(a.saturating_add(*b))
            }
            (ValueRange::Constant(a), ValueRange::Range { min, max }) |
            (ValueRange::Range { min, max }, ValueRange::Constant(a)) => {
                ValueRange::range(min.saturating_add(*a), max.saturating_add(*a))
            }
            (ValueRange::Range { min: min1, max: max1 }, ValueRange::Range { min: min2, max: max2 }) => {
                ValueRange::range(
                    min1.saturating_add(*min2),
                    max1.saturating_add(*max2)
                )
            }
            _ => ValueRange::Unknown,
        }
    }

    /// Compute the range after subtracting two ranges
    pub fn subtract(&self, other: &ValueRange) -> ValueRange {
        match (self, other) {
            (ValueRange::Constant(a), ValueRange::Constant(b)) => {
                ValueRange::Constant(a.saturating_sub(*b))
            }
            (ValueRange::Constant(a), ValueRange::Range { min, max }) => {
                ValueRange::range(a.saturating_sub(*max), a.saturating_sub(*min))
            }
            (ValueRange::Range { min, max }, ValueRange::Constant(b)) => {
                ValueRange::range(min.saturating_sub(*b), max.saturating_sub(*b))
            }
            (ValueRange::Range { min: min1, max: max1 }, ValueRange::Range { min: min2, max: max2 }) => {
                ValueRange::range(
                    min1.saturating_sub(*max2),
                    max1.saturating_sub(*min2)
                )
            }
            _ => ValueRange::Unknown,
        }
    }

    /// Compute the range after multiplying two ranges
    pub fn multiply(&self, other: &ValueRange) -> ValueRange {
        match (self, other) {
            (ValueRange::Constant(a), ValueRange::Constant(b)) => {
                ValueRange::Constant(a.saturating_mul(*b))
            }
            (ValueRange::Constant(a), ValueRange::Range { min, max }) |
            (ValueRange::Range { min, max }, ValueRange::Constant(a)) => {
                let products = [a.saturating_mul(*min), a.saturating_mul(*max)];
                let min_p = *products.iter().min()
                    .expect("products array contains at least 2 elements");
                let max_p = *products.iter().max()
                    .expect("products array contains at least 2 elements");
                ValueRange::range(min_p, max_p)
            }
            (ValueRange::Range { min: min1, max: max1 }, ValueRange::Range { min: min2, max: max2 }) => {
                let products = [
                    min1.saturating_mul(*min2),
                    min1.saturating_mul(*max2),
                    max1.saturating_mul(*min2),
                    max1.saturating_mul(*max2),
                ];
                let min_p = *products.iter().min()
                    .expect("products array contains at least 2 elements");
                let max_p = *products.iter().max()
                    .expect("products array contains at least 2 elements");
                ValueRange::range(min_p, max_p)
            }
            _ => ValueRange::Unknown,
        }
    }
}

/// Range analyzer that tracks value ranges through the program
pub struct RangeAnalyzer {
    /// Map from variable name to its current range
    ranges: HashMap<String, ValueRange>,
}

impl RangeAnalyzer {
    pub fn new() -> Self {
        RangeAnalyzer {
            ranges: HashMap::new(),
        }
    }

    /// Set the range for a variable
    pub fn set_range(&mut self, var: &str, range: ValueRange) {
        self.ranges.insert(var.to_string(), range);
    }

    /// Get the range for a variable
    pub fn get_range(&self, var: &str) -> ValueRange {
        self.ranges.get(var).cloned().unwrap_or(ValueRange::Unknown)
    }

    /// Analyze an expression and return its value range
    pub fn analyze_expression(&mut self, expr: &TypedExpression) -> ValueRange {
        match expr {
            TypedExpression::Number(value) => {
                // For now, treat all numbers as potentially large integers
                // In the future, we could track integer vs float
                if value.fract() == 0.0 && *value >= i64::MIN as f64 && *value <= i64::MAX as f64 {
                    ValueRange::constant(*value as i64)
                } else {
                    ValueRange::Unknown
                }
            }

            TypedExpression::Bool(_) |
            TypedExpression::StringLiteral(_) => {
                ValueRange::Unknown
            }

            TypedExpression::Variable(name) => {
                self.get_range(name)
            }

            TypedExpression::BinaryOp { operation, left, right } => {
                let left_range = self.analyze_expression(left);
                let right_range = self.analyze_expression(right);

                match operation {
                    BinaryOperation::Add => left_range.add(&right_range),
                    BinaryOperation::Subtract => left_range.subtract(&right_range),
                    BinaryOperation::Multiply => left_range.multiply(&right_range),
                    _ => ValueRange::Unknown,
                }
            }

            TypedExpression::Call { .. } => {
                // Function return values are unknown
                ValueRange::Unknown
            }

            _ => ValueRange::Unknown,
        }
    }

    /// Analyze a statement and update variable ranges
    pub fn analyze_statement(&mut self, stmt: &TypedStatement) {
        match stmt {
            TypedStatement::Declare { name, value, .. } => {
                if let Some(value_expr) = value {
                    let range = self.analyze_expression(value_expr);
                    self.set_range(name, range);
                }
            }

            TypedStatement::Assign { name, value } => {
                let range = self.analyze_expression(value);
                self.set_range(name, range);
            }

            TypedStatement::If { then, else_block, .. } => {
                // Analyze both branches
                for stmt in then {
                    self.analyze_statement(stmt);
                }
                for stmt in else_block {
                    self.analyze_statement(stmt);
                }
            }

            TypedStatement::While { body, .. } |
            TypedStatement::For { body, .. } => {
                // Analyze loop body (conservative: assume unknown after loops)
                for stmt in body {
                    self.analyze_statement(stmt);
                }
            }

            _ => {}
        }
    }

    /// Analyze a function and return range information
    pub fn analyze_function(&mut self, func: &TypedFunction) -> HashMap<String, ValueRange> {
        // Reset ranges for new function
        self.ranges.clear();

        // Set parameter ranges to unknown
        for param in &func.params {
            self.set_range(&param.name, ValueRange::Unknown);
        }

        // Analyze function body
        for stmt in &func.body {
            self.analyze_statement(stmt);
        }

        self.ranges.clone()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_constant_range() {
        let r = ValueRange::constant(42);
        assert_eq!(r.min(), Some(42));
        assert_eq!(r.max(), Some(42));
    }

    #[test]
    fn test_range_addition() {
        let r1 = ValueRange::range(10, 20);
        let r2 = ValueRange::range(5, 15);
        let result = r1.add(&r2);

        assert_eq!(result.min(), Some(15));
        assert_eq!(result.max(), Some(35));
    }

    #[test]
    fn test_overflow_detection_i32_safe() {
        let r1 = ValueRange::range(10, 100);
        let r2 = ValueRange::range(20, 200);

        assert!(!r1.can_add_overflow_i32(&r2)); // 10+20=30, 100+200=300, safe
    }

    #[test]
    fn test_overflow_detection_i32_unsafe() {
        let r1 = ValueRange::constant(i32::MAX as i64);
        let r2 = ValueRange::constant(1);

        assert!(r1.can_add_overflow_i32(&r2)); // MAX+1 overflows
    }

    #[test]
    fn test_mul_overflow_detection() {
        let r1 = ValueRange::constant(100000);
        let r2 = ValueRange::constant(100000);

        assert!(r1.can_mul_overflow_i32(&r2)); // 100000*100000 > i32::MAX
    }
}
