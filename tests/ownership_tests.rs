use clara_compiler::{compile_module, CompileOptions};

#[test]
#[ignore] // TDD RED: Will fail until ownership tracker is implemented
fn test_use_after_move_detected() {
    let options = CompileOptions {
        input: "tests/ownership_test.clara".to_string(),
        output: "test_output".to_string(),
        verify: true,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: false,
    };

    let result = compile_module(&options);

    // Should fail with ownership error
    assert!(result.is_err(), "Expected use-after-move error");
    let error = result.unwrap_err().to_string();
    assert!(
        error.contains("use of moved value") || error.contains("moved"),
        "Expected 'use of moved value' error, got: {}",
        error
    );
}

#[test]
#[ignore] // TDD RED: Will fail until ownership tracker is implemented
fn test_double_move_detected() {
    let options = CompileOptions {
        input: "tests/ownership_test.clara".to_string(),
        output: "test_output".to_string(),
        verify: true,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: false,
    };

    let result = compile_module(&options);

    assert!(result.is_err(), "Expected double move error");
    let error = result.unwrap_err().to_string();
    assert!(
        error.contains("use of moved value") || error.contains("moved"),
        "Expected move error, got: {}",
        error
    );
}

#[test]
#[ignore] // TDD RED: Will fail until borrow checker is implemented
fn test_multiple_immutable_borrows_allowed() {
    // This should SUCCEED - multiple immutable borrows are allowed
    let options = CompileOptions {
        input: "tests/ownership_test.clara".to_string(),
        output: "test_output".to_string(),
        verify: true,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: false,
    };

    let result = compile_module(&options);

    // The overall compilation will fail due to other tests, but this specific
    // function should not have borrow errors
    // TODO: Test individual functions when function-level compilation is supported
}

#[test]
#[ignore] // TDD RED: Will fail until borrow checker is implemented
fn test_mutable_immutable_conflict_detected() {
    let options = CompileOptions {
        input: "tests/ownership_test.clara".to_string(),
        output: "test_output".to_string(),
        verify: true,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: false,
    };

    let result = compile_module(&options);

    assert!(result.is_err(), "Expected borrow conflict error");
    let error = result.unwrap_err().to_string();
    assert!(
        error.contains("borrow") || error.contains("conflict") || error.contains("cannot borrow"),
        "Expected borrow conflict error, got: {}",
        error
    );
}

#[test]
#[ignore] // TDD RED: Will fail until borrow checker is implemented
fn test_multiple_mutable_borrows_detected() {
    let options = CompileOptions {
        input: "tests/ownership_test.clara".to_string(),
        output: "test_output".to_string(),
        verify: true,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: false,
    };

    let result = compile_module(&options);

    assert!(result.is_err(), "Expected multiple mutable borrow error");
    let error = result.unwrap_err().to_string();
    assert!(
        error.contains("borrow") || error.contains("conflict") || error.contains("cannot borrow"),
        "Expected mutable borrow conflict, got: {}",
        error
    );
}

#[test]
#[ignore] // TDD RED: Will fail until ownership tracker is implemented
fn test_borrow_after_move_detected() {
    let options = CompileOptions {
        input: "tests/ownership_test.clara".to_string(),
        output: "test_output".to_string(),
        verify: true,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: false,
    };

    let result = compile_module(&options);

    assert!(result.is_err(), "Expected borrow-after-move error");
    let error = result.unwrap_err().to_string();
    assert!(
        error.contains("moved") || error.contains("use of moved value"),
        "Expected use-after-move error, got: {}",
        error
    );
}

#[test]
#[ignore] // TDD RED: Will fail until borrow checker is implemented
fn test_move_while_borrowed_detected() {
    let options = CompileOptions {
        input: "tests/ownership_test.clara".to_string(),
        output: "test_output".to_string(),
        verify: true,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: false,
    };

    let result = compile_module(&options);

    assert!(result.is_err(), "Expected move-while-borrowed error");
    let error = result.unwrap_err().to_string();
    assert!(
        error.contains("borrowed") || error.contains("borrow") || error.contains("cannot move"),
        "Expected move-while-borrowed error, got: {}",
        error
    );
}

#[test]
#[ignore] // TDD RED: Will fail until ownership tracker is implemented
fn test_implicit_move_detected() {
    let options = CompileOptions {
        input: "tests/ownership_test.clara".to_string(),
        output: "test_output".to_string(),
        verify: true,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: false,
    };

    let result = compile_module(&options);

    assert!(result.is_err(), "Expected implicit move error");
    let error = result.unwrap_err().to_string();
    assert!(
        error.contains("moved") || error.contains("use of moved value"),
        "Expected move error, got: {}",
        error
    );
}

#[test]
#[ignore] // TDD RED: Will fail until ownership tracker is implemented
fn test_copy_types_allowed() {
    // This should SUCCEED - Copy types don't move
    // We'll test this separately when ownership tracker is implemented
}

// Unit tests for OwnershipChecker (to be implemented)
#[cfg(test)]
mod ownership_checker_tests {
    // These will be implemented along with the OwnershipChecker module

    #[test]
    #[ignore] // TDD RED
    fn test_tracker_marks_variable_as_moved() {
        // Test that OwnershipChecker correctly tracks moved variables
    }

    #[test]
    #[ignore] // TDD RED
    fn test_tracker_detects_use_after_move() {
        // Test that checker rejects use of moved variable
    }

    #[test]
    #[ignore] // TDD RED
    fn test_tracker_allows_multiple_immutable_borrows() {
        // Test that checker allows &T + &T
    }

    #[test]
    #[ignore] // TDD RED
    fn test_tracker_rejects_mut_and_immut_borrow() {
        // Test that checker rejects &mut T + &T
    }

    #[test]
    #[ignore] // TDD RED
    fn test_tracker_rejects_multiple_mut_borrows() {
        // Test that checker rejects &mut T + &mut T
    }

    #[test]
    #[ignore] // TDD RED
    fn test_tracker_releases_borrows_at_scope_end() {
        // Test that borrows are released when they go out of scope
    }

    #[test]
    #[ignore] // TDD RED
    fn test_copy_types_are_not_moved() {
        // Test that int32, bool, etc. are copied not moved
    }

    #[test]
    #[ignore] // TDD RED
    fn test_move_types_require_explicit_or_implicit_move() {
        // Test that array, string require move semantics
    }
}
