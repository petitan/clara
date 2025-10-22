//! Abstract Syntax Tree (AST) for CLARA
//!
//! This module defines the complete AST representation for CLARA programs,
//! including both the untyped AST (from parsing) and the typed AST (after type checking).
//!
//! # Structure
//!
//! - **Untyped AST**: Direct representation of parsed JSON input
//!   - `Module`, `Function`, `Statement`, `Expression`
//!   - Used by parser and type checker
//!
//! - **Typed AST**: Fully type-checked representation
//!   - `TypedModule`, `TypedFunction`, `TypedStatement`, `TypedExpression`
//!   - Used by code generator and verifier
//!
//! # Type System
//!
//! CLARA supports:
//! - Primitive types: `int32`, `int64`, `float32`, `float64`, `bool`, `string`, `void`
//! - Compound types: `struct`, `enum`, `array<T>`
//! - Generic types: `Option<T>`, `Result<T, E>`
//!
//! # Design by Contract
//!
//! Functions include `requires` (preconditions) and `ensures` (postconditions)
//! represented as `Contract` structs.

pub mod types;

pub use types::*;
