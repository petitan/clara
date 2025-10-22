//! Ownership Tracking for CLARA
//!
//! This module implements Rust-inspired ownership and borrow checking for CLARA.
//! It ensures memory safety through compile-time validation of:
//! - R8: Ownership Safety (use-after-move detection)
//! - R9: Borrow Safety (aliasing rules)
//! - R10: Lifetime Safety (scope-based validation)
//!
//! # Design
//!
//! The [`OwnershipChecker`] tracks the ownership state of all variables during
//! type checking. Variables can be in one of several states:
//! - **Owned**: Variable owns its value and can be used freely
//! - **Moved**: Variable's value has been moved, cannot be used
//! - **Borrowed**: Variable is currently borrowed (immutably or mutably)
//!
//! # Rules
//!
//! ## R8: Ownership Rules
//! - Every value has exactly one owner
//! - Assignment moves ownership (for non-Copy types)
//! - Use-after-move is a compile error
//!
//! ## R9: Borrowing Rules
//! - Either multiple immutable borrows (`&T`) OR one mutable borrow (`&mut T`)
//! - Cannot borrow as mutable while immutable borrow exists
//! - Cannot have multiple mutable borrows
//!
//! ## R10: Lifetime Rules
//! - Borrows must not outlive their owner
//! - Cannot move while borrowed
//! - Cannot borrow after move

use crate::ast::Type;
use anyhow::{anyhow, Result};
use std::collections::{HashMap, HashSet};

/// Tracks the borrow state of a variable
#[derive(Debug, Clone, PartialEq)]
enum BorrowState {
    /// No active borrows
    None,

    /// One or more immutable borrows active
    /// Stores count of active immutable borrows
    Immutable(usize),

    /// Exactly one mutable borrow active
    Mutable,
}

/// Ownership and borrow checker for CLARA variables
///
/// Tracks the ownership state of variables during type checking to enforce
/// memory safety rules at compile time.
///
/// # Example
///
/// ```ignore
/// let mut checker = OwnershipChecker::new();
///
/// // Declare a new variable
/// checker.declare_variable("arr", Type::Array(Box::new(Type::Int32)));
///
/// // Move the variable
/// checker.mark_as_moved("arr", "test.clara:10")?;
///
/// // Try to use after move - ERROR
/// checker.check_can_use("arr", "test.clara:11")?; // Error!
/// ```
#[derive(Debug)]
pub struct OwnershipChecker {
    /// Variables that are currently owned (not moved)
    owned: HashSet<String>,

    /// Variables that have been moved
    moved: HashSet<String>,

    /// Active borrows for each variable
    borrows: HashMap<String, BorrowState>,

    /// Type information for each variable (needed for Copy check)
    types: HashMap<String, Type>,
}

impl OwnershipChecker {
    /// Create a new ownership checker
    pub fn new() -> Self {
        Self {
            owned: HashSet::new(),
            moved: HashSet::new(),
            borrows: HashMap::new(),
            types: HashMap::new(),
        }
    }

    /// Declare a new variable with ownership
    ///
    /// Registers a variable as owned. The variable can be used until it's moved.
    ///
    /// # Arguments
    ///
    /// * `name` - Variable name
    /// * `var_type` - Type of the variable (for Copy checking)
    pub fn declare_variable(&mut self, name: &str, var_type: Type) {
        self.owned.insert(name.to_string());
        self.types.insert(name.to_string(), var_type);
        self.borrows.insert(name.to_string(), BorrowState::None);
    }

    /// Check if a variable has been moved
    ///
    /// # Arguments
    ///
    /// * `name` - Variable name to check
    ///
    /// # Returns
    ///
    /// `true` if the variable was moved, `false` otherwise
    pub fn is_moved(&self, name: &str) -> bool {
        self.moved.contains(name)
    }

    /// Check if a variable is Copy type
    ///
    /// Copy types (primitives like int32, bool) are copied on assignment
    /// instead of moved.
    ///
    /// # Arguments
    ///
    /// * `name` - Variable name
    ///
    /// # Returns
    ///
    /// `true` if the variable has a Copy type
    fn is_copy_type(&self, name: &str) -> bool {
        self.types
            .get(name)
            .map(|t| t.is_copy())
            .unwrap_or(false)
    }

    /// Mark a variable as moved
    ///
    /// After marking as moved, the variable cannot be used anymore.
    /// This is called when:
    /// - Explicit move: `{"move": "var"}`
    /// - Implicit move: `let x = y` where y is non-Copy
    /// - Function argument passing (for non-Copy types)
    ///
    /// # Arguments
    ///
    /// * `name` - Variable to mark as moved
    /// * `location` - Source location for error reporting
    ///
    /// # Errors
    ///
    /// Returns error if:
    /// - Variable doesn't exist
    /// - Variable was already moved
    /// - Variable is currently borrowed
    pub fn mark_as_moved(&mut self, name: &str, location: &str) -> Result<()> {
        // Check if variable exists
        if !self.owned.contains(name) && !self.moved.contains(name) {
            return Err(anyhow!("{}: Variable '{}' not found", location, name));
        }

        // Check if already moved
        if self.is_moved(name) {
            return Err(anyhow!(
                "{}: Use of moved value '{}' (moved earlier)",
                location, name
            ));
        }

        // Check if currently borrowed
        if let Some(borrow_state) = self.borrows.get(name) {
            match borrow_state {
                BorrowState::Immutable(count) if *count > 0 => {
                    return Err(anyhow!(
                        "{}: Cannot move '{}' while immutably borrowed ({} active borrows)",
                        location, name, count
                    ));
                }
                BorrowState::Mutable => {
                    return Err(anyhow!(
                        "{}: Cannot move '{}' while mutably borrowed",
                        location, name
                    ));
                }
                _ => {}
            }
        }

        // Mark as moved
        self.owned.remove(name);
        self.moved.insert(name.to_string());

        Ok(())
    }

    /// Check if a variable can be used (not moved)
    ///
    /// Validates that the variable is still owned and hasn't been moved.
    ///
    /// # Arguments
    ///
    /// * `name` - Variable to check
    /// * `location` - Source location for error reporting
    ///
    /// # Errors
    ///
    /// Returns error if the variable has been moved
    pub fn check_can_use(&self, name: &str, location: &str) -> Result<()> {
        if self.is_moved(name) {
            return Err(anyhow!(
                "{}: Use of moved value '{}' (ownership was transferred)",
                location, name
            ));
        }

        Ok(())
    }

    /// Add a borrow to a variable
    ///
    /// Tracks a new borrow (immutable or mutable) of a variable.
    /// Enforces the borrowing rules:
    /// - Multiple `&T` allowed
    /// - Only one `&mut T` allowed
    /// - Cannot mix `&T` and `&mut T`
    ///
    /// # Arguments
    ///
    /// * `name` - Variable to borrow
    /// * `mutable` - `true` for `&mut T`, `false` for `&T`
    /// * `location` - Source location for error reporting
    ///
    /// # Errors
    ///
    /// Returns error if:
    /// - Variable was moved
    /// - Borrow conflicts with existing borrows
    pub fn add_borrow(&mut self, name: &str, mutable: bool, location: &str) -> Result<()> {
        // Check if moved
        if self.is_moved(name) {
            return Err(anyhow!(
                "{}: Cannot borrow moved value '{}'",
                location, name
            ));
        }

        // Get current borrow state
        let current_state = self.borrows.get(name).cloned().unwrap_or(BorrowState::None);

        // Check borrow conflicts
        match (&current_state, mutable) {
            // No existing borrows - OK
            (BorrowState::None, _) => {
                let new_state = if mutable {
                    BorrowState::Mutable
                } else {
                    BorrowState::Immutable(1)
                };
                self.borrows.insert(name.to_string(), new_state);
            }

            // Existing immutable borrows + new immutable - OK
            (BorrowState::Immutable(count), false) => {
                self.borrows
                    .insert(name.to_string(), BorrowState::Immutable(count + 1));
            }

            // Existing immutable borrows + new mutable - ERROR
            (BorrowState::Immutable(count), true) => {
                return Err(anyhow!(
                    "{}: Cannot borrow '{}' as mutable because it is already borrowed as immutable ({} active borrows)",
                    location, name, count
                ));
            }

            // Existing mutable borrow + any new borrow - ERROR
            (BorrowState::Mutable, true) => {
                return Err(anyhow!(
                    "{}: Cannot borrow '{}' as mutable more than once at a time",
                    location, name
                ));
            }

            (BorrowState::Mutable, false) => {
                return Err(anyhow!(
                    "{}: Cannot borrow '{}' as immutable because it is already borrowed as mutable",
                    location, name
                ));
            }
        }

        Ok(())
    }

    /// Release a borrow from a variable
    ///
    /// Called when a borrow goes out of scope. Decrements the borrow count
    /// for immutable borrows, or clears mutable borrow.
    ///
    /// # Arguments
    ///
    /// * `name` - Variable whose borrow to release
    /// * `mutable` - Type of borrow to release
    pub fn release_borrow(&mut self, name: &str, mutable: bool) {
        if let Some(current_state) = self.borrows.get(name).cloned() {
            match (current_state, mutable) {
                // Release immutable borrow
                (BorrowState::Immutable(count), false) if count > 1 => {
                    self.borrows
                        .insert(name.to_string(), BorrowState::Immutable(count - 1));
                }
                (BorrowState::Immutable(1), false) => {
                    self.borrows.insert(name.to_string(), BorrowState::None);
                }

                // Release mutable borrow
                (BorrowState::Mutable, true) => {
                    self.borrows.insert(name.to_string(), BorrowState::None);
                }

                _ => {
                    // Mismatched release - ignore for now
                }
            }
        }
    }

    /// Handle variable assignment (implicit move for non-Copy types)
    ///
    /// When assigning a non-Copy variable to another, this is an implicit move.
    /// Copy types are copied instead.
    ///
    /// # Arguments
    ///
    /// * `source` - Source variable being assigned
    /// * `location` - Source location for error reporting
    ///
    /// # Errors
    ///
    /// Returns error if source variable was moved (for non-Copy types)
    pub fn handle_assignment(&mut self, source: &str, location: &str) -> Result<()> {
        // Check if source exists
        if !self.owned.contains(source) && !self.moved.contains(source) {
            // Variable might be a parameter or something else, allow it
            return Ok(());
        }

        // If it's a Copy type, no move happens
        if self.is_copy_type(source) {
            return Ok(());
        }

        // Non-Copy type - this is an implicit move
        self.mark_as_moved(source, location)?;

        Ok(())
    }
}

impl Default for OwnershipChecker {
    fn default() -> Self {
        Self::new()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_declare_and_use() {
        let mut checker = OwnershipChecker::new();
        checker.declare_variable("x", Type::Int32);

        // Should be able to use
        assert!(checker.check_can_use("x", "test:1").is_ok());
        assert!(!checker.is_moved("x"));
    }

    #[test]
    fn test_move_non_copy_type() {
        let mut checker = OwnershipChecker::new();
        checker.declare_variable("arr", Type::Array(Box::new(Type::Int32)));

        // Move the array
        assert!(checker.mark_as_moved("arr", "test:1").is_ok());

        // Cannot use after move
        assert!(checker.check_can_use("arr", "test:2").is_err());
        assert!(checker.is_moved("arr"));
    }

    #[test]
    fn test_double_move_error() {
        let mut checker = OwnershipChecker::new();
        checker.declare_variable("arr", Type::Array(Box::new(Type::Int32)));

        // First move OK
        assert!(checker.mark_as_moved("arr", "test:1").is_ok());

        // Second move ERROR
        let result = checker.mark_as_moved("arr", "test:2");
        assert!(result.is_err());
        assert!(result.unwrap_err().to_string().contains("moved"));
    }

    #[test]
    fn test_multiple_immutable_borrows_allowed() {
        let mut checker = OwnershipChecker::new();
        checker.declare_variable("arr", Type::Array(Box::new(Type::Int32)));

        // First immutable borrow
        assert!(checker.add_borrow("arr", false, "test:1").is_ok());

        // Second immutable borrow - OK
        assert!(checker.add_borrow("arr", false, "test:2").is_ok());

        // Third immutable borrow - OK
        assert!(checker.add_borrow("arr", false, "test:3").is_ok());
    }

    #[test]
    fn test_mutable_and_immutable_conflict() {
        let mut checker = OwnershipChecker::new();
        checker.declare_variable("arr", Type::Array(Box::new(Type::Int32)));

        // Mutable borrow first
        assert!(checker.add_borrow("arr", true, "test:1").is_ok());

        // Immutable borrow - ERROR
        let result = checker.add_borrow("arr", false, "test:2");
        assert!(result.is_err());
        assert!(result.unwrap_err().to_string().contains("already borrowed"));
    }

    #[test]
    fn test_multiple_mutable_borrows_error() {
        let mut checker = OwnershipChecker::new();
        checker.declare_variable("arr", Type::Array(Box::new(Type::Int32)));

        // First mutable borrow
        assert!(checker.add_borrow("arr", true, "test:1").is_ok());

        // Second mutable borrow - ERROR
        let result = checker.add_borrow("arr", true, "test:2");
        assert!(result.is_err());
        assert!(result.unwrap_err().to_string().contains("more than once"));
    }

    #[test]
    fn test_borrow_after_move_error() {
        let mut checker = OwnershipChecker::new();
        checker.declare_variable("arr", Type::Array(Box::new(Type::Int32)));

        // Move
        assert!(checker.mark_as_moved("arr", "test:1").is_ok());

        // Borrow after move - ERROR
        let result = checker.add_borrow("arr", false, "test:2");
        assert!(result.is_err());
        assert!(result.unwrap_err().to_string().contains("moved"));
    }

    #[test]
    fn test_move_while_borrowed_error() {
        let mut checker = OwnershipChecker::new();
        checker.declare_variable("arr", Type::Array(Box::new(Type::Int32)));

        // Borrow
        assert!(checker.add_borrow("arr", false, "test:1").is_ok());

        // Move while borrowed - ERROR
        let result = checker.mark_as_moved("arr", "test:2");
        assert!(result.is_err());
        assert!(result.unwrap_err().to_string().contains("borrowed"));
    }

    #[test]
    fn test_copy_type_no_move() {
        let mut checker = OwnershipChecker::new();
        checker.declare_variable("x", Type::Int32);

        // Assignment of Copy type doesn't move
        assert!(checker.handle_assignment("x", "test:1").is_ok());

        // x is still usable
        assert!(checker.check_can_use("x", "test:2").is_ok());
        assert!(!checker.is_moved("x"));
    }

    #[test]
    fn test_non_copy_assignment_moves() {
        let mut checker = OwnershipChecker::new();
        checker.declare_variable("arr", Type::Array(Box::new(Type::Int32)));

        // Assignment of non-Copy type moves
        assert!(checker.handle_assignment("arr", "test:1").is_ok());

        // arr is now moved
        assert!(checker.is_moved("arr"));
        assert!(checker.check_can_use("arr", "test:2").is_err());
    }

    #[test]
    fn test_release_borrow() {
        let mut checker = OwnershipChecker::new();
        checker.declare_variable("arr", Type::Array(Box::new(Type::Int32)));

        // Add immutable borrow
        assert!(checker.add_borrow("arr", false, "test:1").is_ok());

        // Release borrow
        checker.release_borrow("arr", false);

        // Can now add mutable borrow
        assert!(checker.add_borrow("arr", true, "test:2").is_ok());
    }
}
