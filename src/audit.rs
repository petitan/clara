//! Audit Trail Module (R7 Compliance)
//!
//! Provides deterministic SHA256 hashing for functions and modules
//! to enable audit trail verification.
//!
//! # Purpose
//!
//! R7 (Audit Trail Integrity) requires that every function and contract
//! can be cryptographically verified. This module computes deterministic
//! hashes that change if and only if the code or contracts change.
//!
//! # Hash Includes
//!
//! - Function body (all statements)
//! - Preconditions (requires blocks)
//! - Postconditions (ensures blocks)
//!
//! # Example
//!
//! ```rust,ignore
//! use clara_compiler::audit::compute_function_hash;
//!
//! let hash = compute_function_hash(&typed_function);
//! // Hash is deterministic - same code = same hash
//! ```

use crate::ast::TypedFunction;
use sha2::{Digest, Sha256};

/// Compute deterministic SHA256 hash for a typed function
///
/// # Arguments
///
/// * `func` - The typed function to hash
///
/// # Returns
///
/// A hex-encoded SHA256 hash string (64 characters)
///
/// # Determinism
///
/// The hash is computed using the Debug representation of:
/// - Function body statements
/// - Requires contracts (preconditions)
/// - Ensures contracts (postconditions)
///
/// Same function = same hash. Any change = different hash.
///
/// # Example
///
/// ```ignore
/// let hash1 = compute_function_hash(&func);
/// let hash2 = compute_function_hash(&func);
/// assert_eq!(hash1, hash2); // Deterministic
/// ```
pub fn compute_function_hash(func: &TypedFunction) -> String {
    let mut hasher = Sha256::new();

    // Hash function body (debug format gives us a deterministic string)
    for stmt in &func.body {
        let stmt_str = format!("{:?}", stmt);
        hasher.update(stmt_str.as_bytes());
    }

    // Hash requires contracts
    for contract in &func.requires {
        let contract_str = format!("{:?}", contract);
        hasher.update(contract_str.as_bytes());
    }

    // Hash ensures contracts
    for contract in &func.ensures {
        let contract_str = format!("{:?}", contract);
        hasher.update(contract_str.as_bytes());
    }

    // Return hex encoded hash
    let result = hasher.finalize();
    format!("{:x}", result)
}

/// Compute hash for entire module (all functions combined)
///
/// # Arguments
///
/// * `functions` - Slice of all typed functions in the module
///
/// # Returns
///
/// A hex-encoded SHA256 hash string (64 characters)
///
/// # Algorithm
///
/// 1. Compute individual hash for each function
/// 2. Hash all individual hashes together
/// 3. Return final module hash
///
/// This ensures any change to any function changes the module hash.
pub fn compute_module_hash(functions: &[TypedFunction]) -> String {
    let mut hasher = Sha256::new();

    for func in functions {
        let func_hash = compute_function_hash(func);
        hasher.update(func_hash.as_bytes());
    }

    let result = hasher.finalize();
    format!("{:x}", result)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::ast::{TypedStatement, TypedExpression, Type, TypedContract, Visibility};

    #[test]
    fn test_deterministic_hash() {
        let func = create_test_function();
        let hash1 = compute_function_hash(&func);
        let hash2 = compute_function_hash(&func);
        assert_eq!(hash1, hash2, "Hash should be deterministic");
    }

    #[test]
    fn test_different_body_different_hash() {
        let func1 = create_test_function();
        let mut func2 = create_test_function();

        // Change body
        func2.body.push(TypedStatement::Break);

        let hash1 = compute_function_hash(&func1);
        let hash2 = compute_function_hash(&func2);

        assert_ne!(hash1, hash2, "Different bodies should have different hash");
    }

    #[test]
    fn test_different_contract_different_hash() {
        let func1 = create_test_function();
        let mut func2 = create_test_function();

        // Add contract
        func2.requires.push(TypedContract {
            condition: TypedExpression::Bool(true),
            message: Some("test".to_string()),
        });

        let hash1 = compute_function_hash(&func1);
        let hash2 = compute_function_hash(&func2);

        assert_ne!(hash1, hash2, "Different contracts should have different hash");
    }

    fn create_test_function() -> TypedFunction {
        TypedFunction {
            visibility: Visibility::Public,
            name: "test".to_string(),
            params: vec![],
            returns: Type::Int32,
            requires: vec![],
            ensures: vec![],
            locals: vec![],
            body: vec![
                TypedStatement::Return {
                    value: Some(TypedExpression::Number(42.0)),
                },
            ],
        }
    }
}
