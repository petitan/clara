//! String pool and data section management
//!
//! This module handles string literal collection and generation of the WebAssembly data section.
//! Strings are collected during code generation and stored in a string pool with unique offsets.
//! The data section layout: `[length: 4 bytes LE] [string bytes]`

use super::CodeGenerator;
use crate::ast::*;
use anyhow::Result;

impl<'a> CodeGenerator<'a> {
    /// Collect all string literals from the module
    ///
    /// Walks through all functions, statements, and contracts to find string literals.
    /// Each unique string is assigned a memory offset in the string pool.
    ///
    /// # Arguments
    ///
    /// * `module` - The typed module to collect strings from
    pub fn collect_strings(&mut self, module: &TypedModule) {
        for func in &module.functions {
            self.collect_strings_from_function(func);
        }
    }

    /// Collect string literals from a function
    ///
    /// Processes function body, preconditions, and postconditions.
    ///
    /// # Arguments
    ///
    /// * `func` - The typed function to collect strings from
    pub fn collect_strings_from_function(&mut self, func: &TypedFunction) {
        for stmt in &func.body {
            self.collect_strings_from_statement(stmt);
        }
        // Also collect from contracts
        for contract in &func.requires {
            self.collect_strings_from_expr(&contract.condition);
        }
        for contract in &func.ensures {
            self.collect_strings_from_expr(&contract.condition);
        }
    }

    /// Collect string literals from a statement
    ///
    /// Recursively walks through statement structures to find all expressions
    /// containing string literals.
    ///
    /// # Arguments
    ///
    /// * `stmt` - The typed statement to collect strings from
    pub fn collect_strings_from_statement(&mut self, stmt: &TypedStatement) {
        match stmt {
            TypedStatement::Declare { value: Some(expr), .. }
            | TypedStatement::Assign { value: expr, .. }
            | TypedStatement::Return { value: Some(expr) } => {
                self.collect_strings_from_expr(expr);
            }
            TypedStatement::ArraySet { index, value, .. } => {
                self.collect_strings_from_expr(index);
                self.collect_strings_from_expr(value);
            }
            TypedStatement::Call { args, .. } => {
                for arg in args {
                    self.collect_strings_from_expr(arg);
                }
            }
            TypedStatement::If { condition, then, else_block } => {
                self.collect_strings_from_expr(condition);
                for s in then {
                    self.collect_strings_from_statement(s);
                }
                for s in else_block {
                    self.collect_strings_from_statement(s);
                }
            }
            TypedStatement::While { condition, body } => {
                self.collect_strings_from_expr(condition);
                for s in body {
                    self.collect_strings_from_statement(s);
                }
            }
            TypedStatement::For { start, end, body, .. } => {
                self.collect_strings_from_expr(start);
                self.collect_strings_from_expr(end);
                for s in body {
                    self.collect_strings_from_statement(s);
                }
            }
            TypedStatement::DeclareMulti { declarations } => {
                for decl in declarations {
                    if let Some(expr) = &decl.value {
                        self.collect_strings_from_expr(expr);
                    }
                }
            }
            TypedStatement::Print { value } => {
                self.has_print_statement = true;
                self.collect_strings_from_expr(value);
            }
            _ => {}
        }
    }

    /// Collect string literals from an expression
    ///
    /// Adds unique strings to the string pool with allocated memory offsets.
    /// String layout: `[length: 4 bytes] [string data]`
    ///
    /// # Arguments
    ///
    /// * `expr` - The typed expression to collect strings from
    pub fn collect_strings_from_expr(&mut self, expr: &TypedExpression) {
        match expr {
            TypedExpression::StringLiteral(s) => {
                if !self.string_pool.contains_key(s) {
                    let offset = self.string_data_offset;
                    // Reserve space: 4 bytes for length + string bytes
                    self.string_data_offset += 4 + s.len();
                    self.string_pool.insert(s.clone(), offset);
                }
            }
            TypedExpression::BinaryOp { left, right, .. } => {
                self.collect_strings_from_expr(left);
                self.collect_strings_from_expr(right);
            }
            TypedExpression::UnaryOp { operand, .. } => {
                self.collect_strings_from_expr(operand);
            }
            TypedExpression::Call { args, .. } => {
                for arg in args {
                    self.collect_strings_from_expr(arg);
                }
            }
            TypedExpression::ArrayLiteral { elements, .. } => {
                for elem in elements {
                    self.collect_strings_from_expr(elem);
                }
            }
            TypedExpression::ArrayIndex { array, index, .. } => {
                self.collect_strings_from_expr(array);
                self.collect_strings_from_expr(index);
            }
            TypedExpression::ArrayNew { length, .. } => {
                self.collect_strings_from_expr(length);
            }
            _ => {}
        }
    }

    /// Generate WebAssembly data section with string literals
    ///
    /// Creates data section entries for all collected string literals.
    /// Each string is stored with a 4-byte little-endian length prefix.
    ///
    /// # Format
    ///
    /// ```wat
    /// ;; String: "hello"
    /// (data (i32.const 13000) "\x05\x00\x00\x00hello")
    /// ```
    ///
    /// The first 4 bytes (little-endian) contain the string length,
    /// followed by the UTF-8 encoded string bytes.
    ///
    /// # Returns
    ///
    /// WAT code for the data section
    ///
    /// # Errors
    ///
    /// Should not error under normal circumstances (returns Ok always)
    pub fn generate_data_section(&self) -> Result<String> {
        let mut wat = String::new();

        // Sort strings by offset for consistent output
        let mut strings: Vec<(&String, &usize)> = self.string_pool.iter().collect();
        strings.sort_by_key(|(_, offset)| *offset);

        for (string, offset) in strings {
            // Escape string for comment display
            let escaped_comment = string.replace('\\', "\\\\").replace('\n', "\\n").replace('\r', "\\r").replace('\t', "\\t");
            wat.push_str(&self.indent_str());
            wat.push_str(&format!(";; String: \"{}\"\n", escaped_comment));

            // Data section: (data (i32.const offset) "length_as_4_bytes + string_bytes")
            wat.push_str(&self.indent_str());
            wat.push_str(&format!("(data (i32.const {}) \"", offset));

            // Write length as 4 little-endian bytes
            let len = string.len() as u32;
            for byte in len.to_le_bytes() {
                wat.push_str(&format!("\\{:02x}", byte));
            }

            // Write string bytes (escaped)
            for byte in string.as_bytes() {
                if *byte >= 32 && *byte <= 126 && *byte != b'"' && *byte != b'\\' {
                    wat.push(*byte as char);
                } else {
                    wat.push_str(&format!("\\{:02x}", byte));
                }
            }

            wat.push_str("\")\n");
        }

        wat.push('\n');
        Ok(wat)
    }
}
