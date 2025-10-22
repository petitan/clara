//! WebAssembly code generation
//!
//! This module generates WebAssembly Text format (WAT) from typed CLARA AST.
//! Code generation is organized into submodules:
//!
//! - `runtime` - Runtime function generation (arrays, strings, overflow detection)
//! - `types` - Type conversions and utilities
//! - `wasi` - WASI import generation
//! - `data` - String pool and data section management
//! - `contracts` - Contract checking code generation
//! - `expression` - Expression code generation
//! - `statement` - Statement code generation

mod contracts;
mod data;
mod expression;
mod runtime;
mod statement;
mod types;
mod wasi;

use crate::ast::*;
use crate::logger::Logger;
use crate::ContractMode;
use anyhow::Result;
use std::collections::HashMap;

pub struct CodeGenerator<'a> {
    logger: &'a mut Logger,
    indent: usize,
    local_index: HashMap<String, usize>,
    local_types: HashMap<String, Type>, // variable name -> CLARA type
    functions: HashMap<String, Type>, // function name -> return type
    structs: HashMap<String, StructDef>, // struct name -> struct definition
    enums: HashMap<String, EnumDef>, // enum name -> enum definition
    loop_counter: usize,
    loop_labels: Vec<String>,
    contract_mode: ContractMode,
    string_pool: HashMap<String, usize>, // string literal -> memory offset
    string_data_offset: usize, // next free offset in data section (starts at 13000)
    has_print_statement: bool, // whether module uses print statements
    enable_audit: bool, // R7: enable audit trail logging
    function_id_map: HashMap<String, i32>, // function name -> id for audit logging
    match_temp_counter: usize, // counter for match scrutinee temporaries
    array_lit_counter: usize, // counter for array literal temporaries
    audit_hash: Option<String>, // R7: audit trail hash for custom section
}

impl<'a> CodeGenerator<'a> {
    pub fn new(logger: &'a mut Logger, contract_mode: ContractMode, enable_audit: bool) -> Self {
        Self {
            logger,
            indent: 0,
            local_index: HashMap::new(),
            local_types: HashMap::new(),
            functions: HashMap::new(),
            structs: HashMap::new(),
            enums: HashMap::new(),
            loop_counter: 0,
            loop_labels: Vec::new(),
            contract_mode,
            string_pool: HashMap::new(),
            string_data_offset: 13000, // Start after string pool (8192-12288)
            has_print_statement: false,
            enable_audit, // R7: audit trail logging
            function_id_map: HashMap::new(),
            match_temp_counter: 0,
            array_lit_counter: 0,
            audit_hash: None, // Set later if audit enabled
        }
    }

    /// Set audit hash for WASM custom section export (R7)
    ///
    /// The hash will be embedded in the WASM binary as a custom section named "clara_audit".
    /// This enables external verification of the compiled code against the source.
    ///
    /// # Arguments
    ///
    /// * `hash` - SHA256 hash (hex-encoded) of the module functions and contracts
    pub fn set_audit_hash(&mut self, hash: String) {
        self.audit_hash = Some(hash);
    }

    pub fn generate(&mut self, module: &TypedModule) -> Result<String> {
        self.logger.start_phase("CODE GENERATION");

        // First pass: collect all string literals
        self.collect_strings(module);

        // Collect struct definitions
        for struct_def in &module.structs {
            self.structs.insert(struct_def.name.clone(), struct_def.clone());
        }

        // Collect enum definitions
        for enum_def in &module.enums {
            self.enums.insert(enum_def.name.clone(), enum_def.clone());
        }

        // First pass: build function ID map for audit logging (R7)
        for (id, func) in module.functions.iter().enumerate() {
            self.function_id_map.insert(func.name.clone(), id as i32);
        }

        let mut wat = String::from("(module\n");
        self.indent = 1;

        // Generate WASI imports
        let wasi_imports = self.generate_wasi_imports(module, self.has_print_statement)?;
        if !wasi_imports.is_empty() {
            wat.push_str(&wasi_imports);
        }

        // Add memory declaration for runtime
        wat.push_str(&self.indent_str());
        wat.push_str(";; Memory for arrays and strings\n");
        wat.push_str(&self.indent_str());
        wat.push_str("(memory (export \"memory\") 1)\n\n");

        // Add string data section
        if !self.string_pool.is_empty() {
            wat.push_str(&self.indent_str());
            wat.push_str(";; String Data Section\n");
            wat.push_str(&self.generate_data_section()?);
        }

        // Add array runtime functions
        wat.push_str(&self.indent_str());
        wat.push_str(";; Array Runtime\n");
        wat.push_str(&self.generate_array_runtime()?);

        // Add string runtime functions
        wat.push_str(&self.indent_str());
        wat.push_str(";; String Runtime\n");
        wat.push_str(&self.generate_string_runtime()?);

        // Add integer overflow checking runtime
        wat.push_str(&self.indent_str());
        wat.push_str(";; Integer Overflow Detection Runtime\n");
        wat.push_str(&self.generate_integer_overflow_runtime()?);

        // Add float safety runtime
        wat.push_str(&self.indent_str());
        wat.push_str(";; Float Safety Runtime (NaN/Inf protection)\n");
        wat.push_str(&self.generate_float_safety_runtime()?);

        // Add UTF-8 validation runtime
        wat.push_str(&self.indent_str());
        wat.push_str(";; UTF-8 Validation Runtime\n");
        wat.push_str(&self.generate_utf8_validation_runtime()?);

        // Add WASI print runtime (only if print statements are present)
        if self.has_print_statement {
            wat.push_str(&self.indent_str());
            wat.push_str(";; WASI Print Runtime\n");
            wat.push_str(&self.generate_wasi_print_runtime()?);
        }

        // Add contract violation handler (always needed if contracts are enabled)
        if self.contract_mode != ContractMode::Off {
            wat.push_str(&self.indent_str());
            wat.push_str(";; Contract violation handler\n");
            wat.push_str(&self.generate_contract_violation_handler()?);
        }

        // Add audit runtime (R7: Audit Trail Integrity)
        if self.enable_audit {
            wat.push_str(&self.indent_str());
            wat.push_str(";; R7: Audit Trail Runtime\n");
            wat.push_str(&self.generate_audit_runtime()?);
        }

        // Add RC runtime (Phase 3: Reference Counting and Memory Management)
        wat.push_str(&self.indent_str());
        wat.push_str(";; Phase 3: Reference Counting Runtime\n");
        wat.push_str(&self.generate_rc_runtime()?);

        // Collect function signatures (for Call statement return type checking)
        for func in &module.functions {
            self.functions.insert(func.name.clone(), func.returns.clone());
        }

        // Generate user functions
        for func in &module.functions {
            wat.push_str(&self.generate_function(func)?);
        }

        // R7: Add audit trail custom section
        // This embeds the SHA256 hash of the code+contracts into the WASM binary
        // as a custom section, enabling external verification tools to validate
        // that the binary matches the source code.
        if let Some(hash) = &self.audit_hash {
            wat.push_str(&self.indent_str());
            wat.push_str(";; R7: Audit Trail Integrity - Custom Section\n");
            wat.push_str(&self.indent_str());
            wat.push_str(";; Hash: SHA256(functions + contracts)\n");
            wat.push_str(&self.indent_str());
            wat.push_str(&format!("(@custom \"clara_audit\" \"{}\")\n", hash));
        }

        wat.push_str(")");

        self.logger
            .success(&format!("Generated {} functions", module.functions.len()));
        self.logger.end_phase();

        Ok(wat)
    }


    fn generate_function(&mut self, func: &TypedFunction) -> Result<String> {
        self.local_index.clear();
        self.local_types.clear();
        self.match_temp_counter = 0;
        self.array_lit_counter = 0;

        let mut wat = String::new();
        wat.push_str(&self.indent_str());
        wat.push_str(&format!("(func ${}", func.name));

        // Export if public
        if func.visibility == Visibility::Public {
            wat.push_str(&format!(" (export \"{}\")", func.name));
        }

        // Parameters
        for (i, param) in func.params.iter().enumerate() {
            let wasm_type = self.clara_type_to_wasm(&param.param_type);
            wat.push_str(&format!(" (param ${} {})", param.name, wasm_type));
            self.local_index.insert(param.name.clone(), i);
            self.local_types.insert(param.name.clone(), param.param_type.clone());
        }

        // Return type
        if func.returns != Type::Void {
            let wasm_type = self.clara_type_to_wasm(&func.returns);
            wat.push_str(&format!(" (result {})", wasm_type));
        }

        wat.push('\n');
        self.indent += 1;

        // Local variables
        let mut local_counter = func.params.len();

        // Add result local if we have postconditions (but only if user didn't declare it)
        // Only enable postconditions in "all" mode
        let has_postconditions = !func.ensures.is_empty() && self.contract_mode == ContractMode::All;
        let user_has_result = func.locals.iter().any(|l| l.name == "result");

        if has_postconditions && func.returns != Type::Void && !user_has_result {
            let wasm_type = self.clara_type_to_wasm(&func.returns);
            wat.push_str(&self.indent_str());
            wat.push_str(&format!("(local $result {})\n", wasm_type));
            self.local_index.insert("result".to_string(), local_counter);
            self.local_types.insert("result".to_string(), func.returns.clone());
            local_counter += 1;
        }

        for local in &func.locals {
            let wasm_type = self.clara_type_to_wasm(&local.var_type);
            wat.push_str(&self.indent_str());
            wat.push_str(&format!("(local ${} {})\n", local.name, wasm_type));
            self.local_index.insert(local.name.clone(), local_counter);
            self.local_types.insert(local.name.clone(), local.var_type.clone());
            local_counter += 1;
        }

        // PRECONDITIONS (requires) - generate based on contract mode
        let should_gen_preconditions = match self.contract_mode {
            ContractMode::Off => false,
            ContractMode::Entry | ContractMode::All => true,
        };

        if should_gen_preconditions {
            for (_i, contract) in func.requires.iter().enumerate() {
                wat.push_str(&self.generate_contract_check(contract, true, &func.name)?);
            }
        }

        // Function body - add comment only if we have contracts
        let has_contracts = !func.requires.is_empty() || !func.ensures.is_empty();
        if !func.body.is_empty() && has_contracts && self.contract_mode != ContractMode::Off {
            wat.push_str(&self.indent_str());
            wat.push_str(";; BODY\n");
        }

        for stmt in &func.body {
            // If we have postconditions, transform returns to set result + check + return
            if has_postconditions && func.returns != Type::Void {
                wat.push_str(&self.generate_statement_with_postconditions(stmt, &func.ensures, &func.name)?);
            } else {
                wat.push_str(&self.generate_statement(stmt)?);
            }
        }

        // Phase 3: Generate deallocation for owned variables at function end
        // Call __rc_decrement for all non-Copy local variables (arrays, strings)
        for local in &func.locals {
            if local.var_type.is_move() {
                wat.push_str(&self.indent_str());
                wat.push_str(&format!(";; Deallocate owned variable: {}\n", local.name));
                wat.push_str(&self.indent_str());
                wat.push_str(&format!("local.get ${}\n", local.name));
                wat.push_str(&self.indent_str());
                wat.push_str("call $__rc_decrement\n");
            }
        }

        self.indent -= 1;
        wat.push_str(&self.indent_str());
        wat.push_str(")\n");

        Ok(wat)
    }

    fn contains_return(&self, stmts: &[TypedStatement]) -> bool {
        stmts.iter().any(|stmt| match stmt {
            TypedStatement::Return { .. } | TypedStatement::Break | TypedStatement::Continue => true,
            TypedStatement::If { then, else_block, .. } => {
                self.contains_return(then) || self.contains_return(else_block)
            }
            TypedStatement::While { body, .. } => self.contains_return(body),
            TypedStatement::For { body, .. } => self.contains_return(body),
            _ => false,
        })
    }

    fn contains_value_return(&self, stmts: &[TypedStatement]) -> bool {
        stmts.iter().any(|stmt| match stmt {
            TypedStatement::Return { .. } => true,
            TypedStatement::If { then, else_block, .. } => {
                self.contains_value_return(then) || self.contains_value_return(else_block)
            }
            TypedStatement::While { body, .. } => self.contains_value_return(body),
            TypedStatement::For { body, .. } => self.contains_value_return(body),
            _ => false,
        })
    }

    fn indent_str(&self) -> String {
        "  ".repeat(self.indent)
    }
}
