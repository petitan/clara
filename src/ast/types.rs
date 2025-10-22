//! AST Type Definitions
//!
//! This module contains all type definitions for CLARA's Abstract Syntax Tree,
//! including both untyped and typed representations.
//!
//! # Type System
//!
//! The [`Type`] enum represents CLARA's type system with support for:
//! - Primitives: int32, int64, float32, float64, bool, string, void
//! - Compound: struct, enum, array
//! - Generic: Option, Result
//!
//! # AST Phases
//!
//! ## 1. Untyped AST (Parsing)
//!
//! Directly deserialized from JSON input:
//! - [`Module`] - Program module
//! - [`Function`] - Function definition with contracts
//! - [`Statement`] - Control flow and operations
//! - [`Expression`] - Values and computations
//!
//! ## 2. Typed AST (After Type Checking)
//!
//! Enriched with type information:
//! - [`TypedModule`], [`TypedFunction`], [`TypedStatement`], [`TypedExpression`]
//! - Operations resolved to [`BinaryOperation`] and [`UnaryOperation`]
//! - Types fully resolved and validated
//!
//! # Design by Contract
//!
//! Functions include:
//! - [`Contract`] - Preconditions (requires) and postconditions (ensures)
//! - Validated during type checking
//! - Enforced at runtime based on contract mode
//!
//! # Pattern Matching
//!
//! Support for enum pattern matching:
//! - [`MatchArm`] with [`Pattern`] for untyped AST
//! - [`TypedMatchArm`] with [`TypedPattern`] for typed AST

use serde::{Deserialize, Serialize};

/// Type system for CLARA
///
/// Represents all types in the CLARA language, from primitives to compound types.
/// Types can be deserialized from JSON strings and converted back for display.
///
/// # Examples
///
/// ```
/// use clara_compiler::ast::Type;
///
/// let int_type = Type::from_string("int32");
/// assert_eq!(int_type, Type::Int32);
///
/// let array_type = Type::from_string("array<float64>");
/// assert!(matches!(array_type, Type::Array(_)));
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Serialize)]
#[serde(untagged)]
pub enum Type {
    /// Simple type name (for backward compatibility and parsing)
    /// Will be resolved to concrete types during type checking
    Name(String),

    /// Concrete primitive types
    Int32,
    Int64,
    Float32,
    Float64,
    Bool,
    String,
    Void,

    /// Compound types
    Struct(String),
    Enum(String),
    Array(Box<Type>),

    /// Generic types
    Option(Box<Type>),
    Result(Box<Type>, Box<Type>),

    /// Ownership types (Phase 1: Memory Management)
    /// Immutable borrow: &T
    BorrowImmut(Box<Type>),
    /// Mutable borrow: &mut T
    BorrowMut(Box<Type>),
}

// Custom deserializer: JSON string → Type enum
impl<'de> Deserialize<'de> for Type {
    fn deserialize<D>(deserializer: D) -> std::result::Result<Self, D::Error>
    where
        D: serde::Deserializer<'de>,
    {
        let s = std::string::String::deserialize(deserializer)?;
        Ok(Type::from_string(&s))
    }
}

impl Type {
    /// Parse a type string into a concrete Type
    pub fn from_string(s: &str) -> Self {
        // Handle borrow types first (before other checks)
        if let Some(rest) = s.strip_prefix("&mut ") {
            // Mutable borrow: &mut T
            return Type::BorrowMut(Box::new(Type::from_string(rest)));
        }
        if let Some(rest) = s.strip_prefix('&') {
            // Immutable borrow: &T
            return Type::BorrowImmut(Box::new(Type::from_string(rest)));
        }

        match s {
            "int32" | "i32" => Type::Int32,
            "int64" | "i64" => Type::Int64,
            "float32" | "f32" => Type::Float32,
            "float64" | "f64" | "number" => Type::Float64, // number = float64 for backward compat
            "bool" | "boolean" => Type::Bool,
            "string" | "str" => Type::String,
            "void" => Type::Void,
            name if name.starts_with("array<") => {
                // Parse array<T>
                let inner = &name[6..name.len()-1];
                Type::Array(Box::new(Type::from_string(inner)))
            }
            name if name.starts_with("Option<") => {
                let inner = &name[7..name.len()-1];
                Type::Option(Box::new(Type::from_string(inner)))
            }
            name if name.starts_with("Result<") => {
                // Parse Result<T, E>
                let inner = &name[7..name.len()-1];
                let parts: Vec<&str> = inner.split(',').map(|s| s.trim()).collect();
                if parts.len() == 2 {
                    Type::Result(
                        Box::new(Type::from_string(parts[0])),
                        Box::new(Type::from_string(parts[1]))
                    )
                } else {
                    Type::Name(name.to_string()) // fallback
                }
            }
            _ => Type::Name(s.to_string()), // Custom struct/enum, resolve later
        }
    }

    /// Get the type name as string (for display/debug)
    pub fn to_string(&self) -> String {
        match self {
            Type::Name(s) => s.clone(),
            Type::Int32 => "int32".to_string(),
            Type::Int64 => "int64".to_string(),
            Type::Float32 => "float32".to_string(),
            Type::Float64 => "float64".to_string(),
            Type::Bool => "bool".to_string(),
            Type::String => "string".to_string(),
            Type::Void => "void".to_string(),
            Type::Struct(name) => name.clone(),
            Type::Enum(name) => name.clone(),
            Type::Array(inner) => format!("array<{}>", inner.to_string()),
            Type::Option(inner) => format!("Option<{}>", inner.to_string()),
            Type::Result(ok, err) => format!("Result<{}, {}>", ok.to_string(), err.to_string()),
            Type::BorrowImmut(inner) => format!("&{}", inner.to_string()),
            Type::BorrowMut(inner) => format!("&mut {}", inner.to_string()),
        }
    }

    /// Check if this is a numeric type
    pub fn is_numeric(&self) -> bool {
        matches!(self, Type::Int32 | Type::Int64 | Type::Float32 | Type::Float64)
    }

    /// Check if this is an integer type
    pub fn is_integer(&self) -> bool {
        matches!(self, Type::Int32 | Type::Int64)
    }

    /// Check if this is a floating point type
    pub fn is_float(&self) -> bool {
        matches!(self, Type::Float32 | Type::Float64)
    }

    /// Check if this type is Copy (can be implicitly copied)
    ///
    /// Copy types are stack-only types that can be duplicated without explicit cloning:
    /// - Primitives: int32, int64, float32, float64, bool
    /// - Borrows: &T and &mut T (references themselves are Copy, though &mut T cannot have multiple copies)
    ///
    /// Move types (non-Copy) require explicit ownership transfer:
    /// - string, array<T>, Option<T>, Result<T,E>
    /// - Structs and enums (depends on fields, conservatively non-Copy for now)
    pub fn is_copy(&self) -> bool {
        match self {
            // Primitive Copy types
            Type::Int32 | Type::Int64 | Type::Float32 | Type::Float64 | Type::Bool => true,

            // Borrows are Copy (the reference itself, not the data)
            Type::BorrowImmut(_) | Type::BorrowMut(_) => true,

            // Heap-allocated types are Move
            Type::String | Type::Array(_) | Type::Option(_) | Type::Result(_, _) => false,

            // Custom types: conservatively non-Copy for now
            // TODO: Analyze struct/enum fields to determine Copy-ness
            Type::Struct(_) | Type::Enum(_) => false,

            // Named types and void
            Type::Name(_) => false, // Unknown, resolve during type checking
            Type::Void => true,     // Void is technically Copy (zero-sized)
        }
    }

    /// Check if this type requires move semantics (non-Copy)
    pub fn is_move(&self) -> bool {
        !self.is_copy()
    }

    /// Get the underlying type of a borrow (strips & or &mut)
    /// Returns None if not a borrow type
    pub fn get_borrowed_type(&self) -> Option<&Type> {
        match self {
            Type::BorrowImmut(inner) | Type::BorrowMut(inner) => Some(inner),
            _ => None,
        }
    }

    /// Check if this is a borrow type (either immutable or mutable)
    pub fn is_borrow(&self) -> bool {
        matches!(self, Type::BorrowImmut(_) | Type::BorrowMut(_))
    }

    /// Check if this is a mutable borrow (&mut T)
    pub fn is_mutable_borrow(&self) -> bool {
        matches!(self, Type::BorrowMut(_))
    }

    /// Check if this is an immutable borrow (&T)
    pub fn is_immutable_borrow(&self) -> bool {
        matches!(self, Type::BorrowImmut(_))
    }
}

/// CLARA Module representation
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Module {
    pub module: String,
    #[serde(default)]
    pub imports: Vec<String>,
    #[serde(default)]
    pub enums: Vec<EnumDef>,
    #[serde(default)]
    pub structs: Vec<StructDef>,
    #[serde(default)]
    pub functions: Vec<Function>,
}

/// Function definition
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Function {
    pub visibility: Visibility,
    pub name: String,
    #[serde(default)]
    pub params: Vec<Parameter>,
    pub returns: Type,
    #[serde(default)]
    #[serde(skip_serializing_if = "Vec::is_empty")]
    pub requires: Vec<Contract>,
    #[serde(default)]
    #[serde(skip_serializing_if = "Vec::is_empty")]
    pub ensures: Vec<Contract>,
    pub body: Vec<Statement>,
}

/// Function parameter
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Parameter {
    pub name: String,
    #[serde(rename = "type")]
    pub param_type: Type,
}

/// Struct definition
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct StructDef {
    pub visibility: Visibility,
    #[serde(rename = "struct")]
    pub name: String,
    pub fields: Vec<Field>,
}

/// Struct field
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Field {
    pub name: String,
    #[serde(rename = "type")]
    pub field_type: Type,
}

/// Enum definition
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct EnumDef {
    pub visibility: Visibility,
    #[serde(rename = "enum")]
    pub name: String,
    pub variants: Vec<EnumVariant>,
}

/// Enum variant
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct EnumVariant {
    pub name: String,
    pub fields: Vec<Field>,  // Empty for unit variants
}

/// Visibility modifier
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum Visibility {
    Public,
    Private,
}

/// Contract condition (requires/ensures)
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Contract {
    pub condition: Expression,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub message: Option<String>,
}

/// Single declaration in a multi-declare statement
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Declaration {
    pub name: String,
    #[serde(rename = "type")]
    pub var_type: Type,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub value: Option<Expression>,
}

/// Statement types
#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(tag = "statement")]
#[serde(rename_all = "lowercase")]
pub enum Statement {
    Declare {
        name: String,
        #[serde(rename = "type")]
        var_type: Type,
        #[serde(skip_serializing_if = "Option::is_none")]
        value: Option<Expression>,
    },
    #[serde(rename = "declare_multi")]
    DeclareMulti {
        declarations: Vec<Declaration>,
    },
    Assign {
        name: String,
        value: Expression,
    },
    #[serde(rename = "array_set")]
    ArraySet {
        array: String,
        index: Expression,
        value: Expression,
    },
    Return {
        #[serde(skip_serializing_if = "Option::is_none")]
        value: Option<Expression>,
    },
    Call {
        function: String,
        #[serde(default)]
        args: Vec<Expression>,
        #[serde(skip_serializing_if = "Option::is_none")]
        store_in: Option<String>,
    },
    If {
        condition: Expression,
        then: Vec<Statement>,
        #[serde(default)]
        #[serde(rename = "else")]
        else_block: Vec<Statement>,
    },
    While {
        condition: Expression,
        body: Vec<Statement>,
    },
    For {
        variable: String,
        #[serde(rename = "type")]
        var_type: Type,
        start: Expression,
        end: Expression,
        body: Vec<Statement>,
    },
    Break,
    Continue,
    Print {
        value: Expression,
    },
    Match {
        scrutinee: Expression,
        arms: Vec<MatchArm>,
    },
    #[serde(other)]
    Unknown,
}

/// Match arm for pattern matching
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct MatchArm {
    pub pattern: Pattern,
    pub body: Vec<Statement>,
}

/// Pattern for match expressions
#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(untagged)]
pub enum Pattern {
    EnumVariant {
        enum_variant: EnumVariantPattern,
    },
}

/// Enum variant pattern
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct EnumVariantPattern {
    pub enum_name: String,
    pub variant: String,
    pub bindings: Vec<String>,
}

/// Struct field initialization (used in struct literals)
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct StructFieldInit {
    pub name: String,
    pub value: Expression,
}

/// Expression types
#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(untagged)]
pub enum Expression {
    /// Number literal
    Number(f64),
    /// Boolean literal
    Bool(bool),
    /// String literal or variable reference
    String(String),
    /// Binary operation
    Operation {
        operation: String,
        operands: Vec<Expression>,
    },
    /// Function call as expression
    Call {
        #[serde(rename = "statement")]
        call_type: Type,
        function: String,
        args: Vec<Expression>,
    },
    /// Array literal
    #[serde(rename = "array")]
    ArrayLiteral {
        elements: Vec<Expression>,
    },
    /// String literal (quoted)
    #[serde(rename = "string_literal")]
    StringLiteral {
        value: String,
    },
    /// Array indexing
    #[serde(rename = "array_index")]
    ArrayIndex {
        array: Box<Expression>,
        index: Box<Expression>,
    },
    /// Struct literal
    #[serde(rename = "struct_literal")]
    StructLiteral {
        struct_name: String,
        fields: Vec<StructFieldInit>,
    },
    /// Field access
    #[serde(rename = "field_access")]
    FieldAccess {
        object: Box<Expression>,
        field: String,
    },
    /// Enum variant construction
    #[serde(rename = "enum_variant")]
    EnumVariant {
        enum_name: String,
        variant: String,
        values: Vec<Expression>,
    },
    /// External function call (e.g., WASI)
    #[serde(rename = "external_call")]
    ExternalCall {
        external_module: String,    // "wasi_snapshot_preview1"
        external_function: String,  // "fd_read"
        args: Vec<Expression>,
    },
    /// Explicit move (ownership transfer) - Phase 1: Memory Management
    /// Syntax: {"move": "variable_name"}
    Move {
        #[serde(rename = "move")]
        variable: String,
    },
    /// Borrow expression - Phase 1: Memory Management
    /// Syntax: {"borrow": "variable_name", "mutable": true/false}
    Borrow {
        #[serde(rename = "borrow")]
        variable: String,
        mutable: bool,
    },
}

/// AST representation after type checking
#[derive(Debug, Clone)]
pub struct TypedModule {
    pub name: String,
    pub imports: Vec<String>,
    pub structs: Vec<StructDef>,
    pub enums: Vec<EnumDef>,
    pub functions: Vec<TypedFunction>,
}

/// Typed contract condition
#[derive(Debug, Clone)]
pub struct TypedContract {
    pub condition: TypedExpression,
    pub message: Option<String>,
}

#[derive(Debug, Clone)]
pub struct TypedFunction {
    pub name: String,
    pub visibility: Visibility,
    pub params: Vec<Parameter>,
    pub returns: Type,
    pub requires: Vec<TypedContract>,
    pub ensures: Vec<TypedContract>,
    pub body: Vec<TypedStatement>,
    pub locals: Vec<LocalVariable>,
}

#[derive(Debug, Clone)]
pub struct LocalVariable {
    pub name: String,
    pub var_type: Type,
}

/// Typed declaration in a multi-declare statement
#[derive(Debug, Clone)]
pub struct TypedDeclaration {
    pub name: String,
    pub var_type: Type,
    pub value: Option<TypedExpression>,
}

#[derive(Debug, Clone)]
pub enum TypedStatement {
    Declare {
        name: String,
        var_type: Type,
        value: Option<TypedExpression>,
    },
    DeclareMulti {
        declarations: Vec<TypedDeclaration>,
    },
    Assign {
        name: String,
        value: TypedExpression,
    },
    ArraySet {
        array: String,
        index: TypedExpression,
        value: TypedExpression,
    },
    Return {
        value: Option<TypedExpression>,
    },
    Call {
        function: String,
        args: Vec<TypedExpression>,
        store_in: Option<String>,
    },
    If {
        condition: TypedExpression,
        then: Vec<TypedStatement>,
        else_block: Vec<TypedStatement>,
    },
    While {
        condition: TypedExpression,
        body: Vec<TypedStatement>,
    },
    For {
        variable: String,
        var_type: Type,
        start: TypedExpression,
        end: TypedExpression,
        body: Vec<TypedStatement>,
    },
    Break,
    Continue,
    Print {
        value: TypedExpression,
    },
    Match {
        scrutinee: TypedExpression,
        arms: Vec<TypedMatchArm>,
        result_type: Type,  // Type of the match expression (if used as expression)
    },
}

/// Typed match arm
#[derive(Debug, Clone)]
pub struct TypedMatchArm {
    pub pattern: TypedPattern,
    pub body: Vec<TypedStatement>,
}

/// Typed pattern
#[derive(Debug, Clone)]
pub enum TypedPattern {
    EnumVariant {
        enum_name: String,
        variant: String,
        bindings: Vec<(String, String)>,  // (name, type)
    },
}

#[derive(Debug, Clone)]
pub enum TypedExpression {
    Number(f64),
    Bool(bool),
    Variable(String),
    StringLiteral(String),
    ArrayLiteral {
        element_type: Type,
        elements: Vec<TypedExpression>,
    },
    ArrayIndex {
        array: Box<TypedExpression>,
        index: Box<TypedExpression>,
        element_type: Type,
    },
    ArrayNew {
        length: Box<TypedExpression>,
        element_type: Type,
    },
    UnaryOp {
        operation: UnaryOperation,
        operand: Box<TypedExpression>,
    },
    BinaryOp {
        operation: BinaryOperation,
        left: Box<TypedExpression>,
        right: Box<TypedExpression>,
    },
    Call {
        function: String,
        args: Vec<TypedExpression>,
    },
    StructLiteral {
        struct_name: String,
        fields: Vec<(String, TypedExpression)>,  // Ordered field assignments
        struct_type: String,  // Full type name for validation
    },
    FieldAccess {
        object: Box<TypedExpression>,
        field: String,
        field_type: String,  // Type of the accessed field
    },
    EnumVariant {
        enum_name: String,
        variant: String,
        values: Vec<TypedExpression>,
        enum_type: String,  // Full enum type name
    },
    /// External function call (e.g., WASI) after type checking
    ExternalCall {
        module: String,      // "wasi_snapshot_preview1"
        function: String,    // "fd_read"
        args: Vec<TypedExpression>,
        return_type: Type,   // Expected return type
    },
    /// Explicit move (ownership transfer) - Phase 1: Memory Management
    Move {
        variable: String,
        var_type: Type,  // Type of the variable being moved
    },
    /// Borrow expression - Phase 1: Memory Management
    Borrow {
        variable: String,
        mutable: bool,
        borrowed_type: Type,  // The borrow type (&T or &mut T)
    },
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum UnaryOperation {
    Not,
}

impl UnaryOperation {
    pub fn from_str(s: &str) -> Option<Self> {
        match s {
            "not" => Some(Self::Not),
            _ => None,
        }
    }

    pub fn to_wasm(&self) -> &'static str {
        match self {
            Self::Not => "i32.eqz",
        }
    }

    pub fn result_type(&self) -> &'static str {
        match self {
            Self::Not => "bool",
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum BinaryOperation {
    Add,
    Subtract,
    Multiply,
    Divide,
    Modulo,
    Equal,
    NotEqual,
    Greater,
    Less,
    GreaterEqual,
    LessEqual,
    And,
    Or,
}

impl BinaryOperation {
    pub fn from_str(s: &str) -> Option<Self> {
        match s {
            "add" => Some(Self::Add),
            "subtract" => Some(Self::Subtract),
            "multiply" => Some(Self::Multiply),
            "divide" => Some(Self::Divide),
            "modulo" => Some(Self::Modulo),
            "equal" => Some(Self::Equal),
            "not_equal" => Some(Self::NotEqual),
            "greater" => Some(Self::Greater),
            "less" => Some(Self::Less),
            "greater_equal" => Some(Self::GreaterEqual),
            "less_equal" => Some(Self::LessEqual),
            "and" => Some(Self::And),
            "or" => Some(Self::Or),
            _ => None,
        }
    }

    pub fn to_wasm(&self) -> &'static str {
        match self {
            Self::Add => "f64.add",
            Self::Subtract => "f64.sub",
            Self::Multiply => "f64.mul",
            Self::Divide => "f64.div",
            Self::Modulo => "f64.rem",
            Self::Equal => "f64.eq",
            Self::NotEqual => "f64.ne",
            Self::Greater => "f64.gt",
            Self::Less => "f64.lt",
            Self::GreaterEqual => "f64.ge",
            Self::LessEqual => "f64.le",
            Self::And => "i32.and",
            Self::Or => "i32.or",
        }
    }

    pub fn result_type(&self) -> &'static str {
        match self {
            Self::Add | Self::Subtract | Self::Multiply | Self::Divide | Self::Modulo => "number",
            Self::Equal | Self::NotEqual | Self::Greater | Self::Less
            | Self::GreaterEqual | Self::LessEqual | Self::And | Self::Or => "bool",
        }
    }

    /// Invert a comparison operation (for contract violation checks)
    pub fn invert(&self) -> Option<Self> {
        match self {
            Self::Equal => Some(Self::NotEqual),
            Self::NotEqual => Some(Self::Equal),
            Self::Greater => Some(Self::LessEqual),
            Self::Less => Some(Self::GreaterEqual),
            Self::GreaterEqual => Some(Self::Less),
            Self::LessEqual => Some(Self::Greater),
            _ => None, // Can't invert non-comparison operations
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_type_from_string_number_maps_to_float64() {
        assert_eq!(Type::from_string("number"), Type::Float64);
    }

    #[test]
    fn test_type_from_string_primitives() {
        assert_eq!(Type::from_string("int32"), Type::Int32);
        assert_eq!(Type::from_string("i32"), Type::Int32);
        assert_eq!(Type::from_string("int64"), Type::Int64);
        assert_eq!(Type::from_string("i64"), Type::Int64);
        assert_eq!(Type::from_string("float32"), Type::Float32);
        assert_eq!(Type::from_string("f32"), Type::Float32);
        assert_eq!(Type::from_string("float64"), Type::Float64);
        assert_eq!(Type::from_string("f64"), Type::Float64);
        assert_eq!(Type::from_string("bool"), Type::Bool);
        assert_eq!(Type::from_string("string"), Type::String);
        assert_eq!(Type::from_string("void"), Type::Void);
    }

    #[test]
    fn test_type_to_string_roundtrip() {
        let types = vec![
            Type::Int32,
            Type::Int64,
            Type::Float32,
            Type::Float64,
            Type::Bool,
            Type::String,
            Type::Void,
        ];

        for t in types {
            let s = t.to_string();
            let parsed = Type::from_string(&s);
            assert_eq!(parsed, t);
        }
    }

    #[test]
    fn test_type_is_numeric() {
        assert!(Type::Int32.is_numeric());
        assert!(Type::Int64.is_numeric());
        assert!(Type::Float32.is_numeric());
        assert!(Type::Float64.is_numeric());
        assert!(!Type::Bool.is_numeric());
        assert!(!Type::String.is_numeric());
    }

    #[test]
    fn test_type_is_integer() {
        assert!(Type::Int32.is_integer());
        assert!(Type::Int64.is_integer());
        assert!(!Type::Float32.is_integer());
        assert!(!Type::Float64.is_integer());
    }

    #[test]
    fn test_type_is_float() {
        assert!(!Type::Int32.is_float());
        assert!(!Type::Int64.is_float());
        assert!(Type::Float32.is_float());
        assert!(Type::Float64.is_float());
    }

    #[test]
    fn test_type_array_parsing() {
        let arr = Type::from_string("array<int32>");
        match arr {
            Type::Array(inner) => assert_eq!(*inner, Type::Int32),
            _ => panic!("Expected Array type"),
        }
    }

    // Phase 1: Memory Management Tests
    #[test]
    fn test_type_immutable_borrow_parsing() {
        let borrow = Type::from_string("&int32");
        match borrow {
            Type::BorrowImmut(inner) => assert_eq!(*inner, Type::Int32),
            _ => panic!("Expected BorrowImmut type"),
        }
    }

    #[test]
    fn test_type_mutable_borrow_parsing() {
        let borrow = Type::from_string("&mut int32");
        match borrow {
            Type::BorrowMut(inner) => assert_eq!(*inner, Type::Int32),
            _ => panic!("Expected BorrowMut type"),
        }
    }

    #[test]
    fn test_type_borrow_to_string() {
        let immut_borrow = Type::BorrowImmut(Box::new(Type::Array(Box::new(Type::Int32))));
        assert_eq!(immut_borrow.to_string(), "&array<int32>");

        let mut_borrow = Type::BorrowMut(Box::new(Type::String));
        assert_eq!(mut_borrow.to_string(), "&mut string");
    }

    #[test]
    fn test_type_is_copy() {
        // Primitives are Copy
        assert!(Type::Int32.is_copy());
        assert!(Type::Bool.is_copy());
        assert!(Type::Float64.is_copy());

        // Heap types are not Copy
        assert!(!Type::String.is_copy());
        assert!(!Type::Array(Box::new(Type::Int32)).is_copy());

        // Borrows themselves are Copy
        assert!(Type::BorrowImmut(Box::new(Type::Int32)).is_copy());
        assert!(Type::BorrowMut(Box::new(Type::String)).is_copy());
    }

    #[test]
    fn test_type_is_borrow() {
        assert!(Type::BorrowImmut(Box::new(Type::Int32)).is_borrow());
        assert!(Type::BorrowMut(Box::new(Type::String)).is_borrow());
        assert!(!Type::Int32.is_borrow());
        assert!(!Type::String.is_borrow());
    }

    #[test]
    fn test_type_get_borrowed_type() {
        let borrow = Type::BorrowImmut(Box::new(Type::Int32));
        assert_eq!(borrow.get_borrowed_type(), Some(&Type::Int32));

        assert_eq!(Type::Int32.get_borrowed_type(), None);
    }
}

// Implement Display for Type (for error messages, logging)
impl std::fmt::Display for Type {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "{}", self.to_string())
    }
}
