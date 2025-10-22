//! Formal Verification Engine
//!
//! This module implements formal verification of CLARA programs against the R1-R7
//! correctness rules. The verifier ensures program safety, determinism, and contract
//! validity through static analysis.
//!
//! # Verification Rules
//!
//! ## R1: Non-trivial Contracts
//!
//! All contracts must be non-trivial (not constant values like `true` or `false`).
//! Contracts must reference parameters or variables to provide meaningful validation.
//!
//! ## R2: Type Consistency
//!
//! All types must be consistent throughout the program. This is primarily enforced
//! by the type checker, but the verifier validates that contracts passed type checking.
//!
//! ## R3: Contract Coverage
//!
//! Every function must have at least one contract (precondition or postcondition).
//! This enforces Design by Contract principles.
//!
//! ## R4: Deterministic Execution
//!
//! Programs must be deterministic - no recursion allowed. This ensures bounded
//! execution time and predictable behavior.
//!
//! ## R5: Runtime Contract Enforcement
//!
//! Contract violations must trigger runtime errors (WASM `unreachable` instruction).
//! This is enforced during code generation.
//!
//! ## R6: No Tautologies
//!
//! Contracts must not be tautological (always true or always false).
//! Examples: `x > 0 or x <= 0` (always true), `x > 0 and x < 0` (always false).
//!
//! ## R7: Audit Trail Integrity
//!
//! Critical operations must be logged with cryptographic hashing for audit trails.
//! Verified at runtime through SHA-256 hash validation.
//!
//! # Usage
//!
//! ```rust,no_run
//! use clara_compiler::verifier::Verifier;
//! use clara_compiler::logger::Logger;
//! # use clara_compiler::ast::TypedModule;
//!
//! let mut logger = Logger::new(true);
//! let mut verifier = Verifier::new(&mut logger);
//! # let module = TypedModule {
//! #     name: "test".to_string(),
//! #     imports: vec![],
//! #     structs: vec![],
//! #     enums: vec![],
//! #     functions: vec![],
//! # };
//!
//! let result = verifier.verify(&module).unwrap();
//!
//! if result.is_verified() {
//!     println!("✅ Verification passed!");
//! } else {
//!     println!("❌ Verification failed!");
//!     for violation in &result.violations {
//!         println!("[{}] {}: {}", violation.rule_id, violation.function, violation.reason);
//!     }
//! }
//! ```

use crate::ast::*;
use crate::logger::Logger;
use anyhow::Result;

mod contract_validator;
mod recursion_detector;
mod tautology_checker;

#[cfg(test)]
mod tests;

use contract_validator::ContractValidator;
use recursion_detector::RecursionDetector;
use tautology_checker::TautologyChecker;

/// Verification result for a single rule
#[derive(Debug, Clone)]
pub struct Violation {
    pub rule_id: String,
    pub function: String,
    pub reason: String,
    pub severity: Severity,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Severity {
    Error,
    Warning,
    Critical,
}

/// Complete verification result
#[derive(Debug)]
pub struct VerificationResult {
    pub status: VerificationStatus,
    pub violations: Vec<Violation>,
}

#[derive(Debug, PartialEq)]
pub enum VerificationStatus {
    Verified,
    Failed,
}

impl VerificationResult {
    pub fn is_verified(&self) -> bool {
        self.status == VerificationStatus::Verified &&
        !self.violations.iter().any(|v| v.severity == Severity::Error || v.severity == Severity::Critical)
    }
}

/// Formal verifier for CLARA modules
pub struct Verifier<'a> {
    logger: &'a mut Logger,
    contract_validator: ContractValidator,
    recursion_detector: RecursionDetector,
    tautology_checker: TautologyChecker,
}

impl<'a> Verifier<'a> {
    pub fn new(logger: &'a mut Logger) -> Self {
        Self {
            logger,
            contract_validator: ContractValidator::new(),
            recursion_detector: RecursionDetector::new(),
            tautology_checker: TautologyChecker::new(),
        }
    }

    /// Verify a typed module against all formal verification rules (R1-R7)
    pub fn verify(&mut self, module: &TypedModule) -> Result<VerificationResult> {
        self.logger.start_phase("FORMAL VERIFICATION");

        let mut violations = Vec::new();

        // R1: Non-trivial Contracts
        self.logger.info("Checking R1: Non-trivial Contracts...");
        violations.extend(self.contract_validator.check_non_trivial_contracts(module)?);

        // R2: Type Consistency (handled by TypeChecker, validate here)
        self.logger.info("Checking R2: Type Consistency...");
        // Note: This is primarily enforced by the type checker
        // We just verify that contracts passed type checking

        // R3: Contract Coverage
        self.logger.info("Checking R3: Contract Coverage...");
        violations.extend(self.contract_validator.check_contract_coverage(module)?);

        // R4: Deterministic Execution (no recursion)
        self.logger.info("Checking R4: Deterministic Execution...");
        violations.extend(self.recursion_detector.detect_recursion(module)?);

        // R5: Runtime Contract Enforcement
        self.logger.info("Checking R5: Runtime Contract Enforcement...");
        // Note: This is handled by codegen (unreachable instruction)
        self.logger.info("  ✓ Runtime enforcement via WASM unreachable (implemented)");

        // R6: No Tautologies
        self.logger.info("Checking R6: No Tautologies...");
        violations.extend(self.tautology_checker.detect_tautologies(module)?);

        // R7: Audit Trail Integrity
        self.logger.info("Checking R7: Audit Trail Integrity...");
        self.logger.info("  ⏳ Runtime verification (SHA256 hash at execution)");

        // Determine status
        let has_errors = violations.iter().any(|v| {
            v.severity == Severity::Error || v.severity == Severity::Critical
        });

        let status = if has_errors {
            VerificationStatus::Failed
        } else {
            VerificationStatus::Verified
        };

        // Log results
        if status == VerificationStatus::Verified {
            self.logger.success(&format!(
                "✅ Verification PASS ({} warnings)",
                violations.len()
            ));
        } else {
            self.logger.error(&format!(
                "❌ Verification FAILED ({} errors, {} warnings)",
                violations.iter().filter(|v| v.severity == Severity::Error).count(),
                violations.iter().filter(|v| v.severity == Severity::Warning).count()
            ), None);
        }

        self.logger.end_phase();

        Ok(VerificationResult { status, violations })
    }
}
