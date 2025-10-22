//! Type checking for CLARA programs
//!
//! This module performs static type checking and type inference for CLARA.
//! Organized into submodules:
//!
//! - `validation` - Type validation and compatibility checking
//! - `expression` - Expression type checking and inference
//! - `statement` - Statement type checking
//! - `function` - Function signature collection and checking
//! - `ownership` - Ownership and borrow checking (Phase 2: Memory Management)

mod expression;
mod function;
mod ownership;
mod statement;
mod validation;

use ownership::OwnershipChecker;

use crate::ast::*;
use crate::logger::Logger;
use anyhow::Result;
use std::collections::HashMap;

pub struct TypeChecker<'a> {
    logger: &'a mut Logger,
    functions: HashMap<String, FunctionSignature>,
    variables: HashMap<String, Type>, // name -> type
    structs: HashMap<String, StructDef>, // name -> struct definition
    enums: HashMap<String, EnumDef>, // name -> enum definition
    loop_depth: usize, // Track nested loop depth for break/continue validation
    ownership: OwnershipChecker, // Phase 2: Ownership and borrow tracking
}

#[derive(Clone)]
pub(super) struct FunctionSignature {
    pub params: Vec<Type>,
    pub returns: Type,
}

impl<'a> TypeChecker<'a> {
    pub fn new(logger: &'a mut Logger) -> Self {
        let mut functions = HashMap::new();

        // Register built-in runtime functions
        // Array runtime
        functions.insert("__array_new".to_string(), FunctionSignature {
            params: vec![Type::Float64],
            returns: Type::Array(Box::new(Type::Float64)),
        });
        functions.insert("__array_get".to_string(), FunctionSignature {
            params: vec![Type::Array(Box::new(Type::Float64)), Type::Float64],
            returns: Type::Float64,
        });
        functions.insert("__array_set".to_string(), FunctionSignature {
            params: vec![Type::Array(Box::new(Type::Float64)), Type::Float64, Type::Float64],
            returns: Type::Void,
        });
        functions.insert("__array_length".to_string(), FunctionSignature {
            params: vec![Type::Array(Box::new(Type::Float64))],
            returns: Type::Float64,
        });

        // String runtime
        functions.insert("__string_length".to_string(), FunctionSignature {
            params: vec![Type::String],
            returns: Type::Float64,
        });
        functions.insert("__string_compare".to_string(), FunctionSignature {
            params: vec![Type::String, Type::String],
            returns: Type::Float64,
        });
        functions.insert("__string_concat".to_string(), FunctionSignature {
            params: vec![Type::String, Type::String],
            returns: Type::String,
        });
        functions.insert("__string_charAt".to_string(), FunctionSignature {
            params: vec![Type::String, Type::Int32],
            returns: Type::Int32,
        });
        functions.insert("__string_substring".to_string(), FunctionSignature {
            params: vec![Type::String, Type::Int32, Type::Int32],
            returns: Type::String,
        });

        // Float safety runtime
        functions.insert("__float_sqrt".to_string(), FunctionSignature {
            params: vec![Type::Float64],
            returns: Type::Float64,
        });

        // UTF-8 validation runtime
        functions.insert("__string_validate_utf8".to_string(), FunctionSignature {
            params: vec![Type::Int32, Type::Int32],
            returns: Type::Int32,
        });

        Self {
            logger,
            functions,
            variables: HashMap::new(),
            structs: HashMap::new(),
            enums: HashMap::new(),
            loop_depth: 0,
            ownership: OwnershipChecker::new(),
        }
    }

    fn collect_structs(&mut self, module: &Module) {
        for struct_def in &module.structs {
            self.structs.insert(struct_def.name.clone(), struct_def.clone());
        }
    }

    fn collect_enums(&mut self, module: &Module) {
        for enum_def in &module.enums {
            self.enums.insert(enum_def.name.clone(), enum_def.clone());
        }
    }

    pub fn check(&mut self, module: &Module) -> Result<TypedModule> {
        self.logger.start_phase("TYPE CHECKING");

        // Collect struct definitions
        self.collect_structs(module);

        // Collect enum definitions
        self.collect_enums(module);

        // Collect function signatures
        self.collect_signatures(module)?;

        // Type check all functions
        let mut typed_functions = Vec::new();
        for func in &module.functions {
            let typed_func = self.check_function(func, &module.module)?;
            typed_functions.push(typed_func);
        }

        if self.logger.has_errors() {
            self.logger.end_phase();
            anyhow::bail!("Type checking failed");
        }

        self.logger
            .success(&format!("All types valid in module {}", module.module));
        self.logger.end_phase();

        Ok(TypedModule {
            name: module.module.clone(),
            imports: module.imports.clone(),
            structs: module.structs.clone(),
            enums: module.enums.clone(),
            functions: typed_functions,
        })
    }
}
