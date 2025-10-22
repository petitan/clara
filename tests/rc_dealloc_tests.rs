use clara_compiler::{compile_module, CompileOptions};
use std::fs;

#[test]
// TDD GREEN Phase 3: RC runtime functions should be generated
fn test_rc_runtime_functions_generated() {
    let options = CompileOptions {
        input: "tests/rc_dealloc_test.clara".to_string(),
        output: "test_rc_output".to_string(),
        verify: true,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: false,
    };

    let result = compile_module(&options);
    assert!(result.is_ok(), "Compilation should succeed");

    // Read generated WAT file
    let wat_content = fs::read_to_string("test_rc_output.wat")
        .expect("Should generate WAT file");

    // Check for RC runtime functions
    assert!(
        wat_content.contains("$__rc_increment"),
        "Should generate __rc_increment function"
    );

    assert!(
        wat_content.contains("$__rc_decrement"),
        "Should generate __rc_decrement function"
    );

    // Cleanup
    let _ = fs::remove_file("test_rc_output.wat");
    let _ = fs::remove_file("test_rc_output.wasm");
}

#[test]
// TDD GREEN Phase 3: Scope deallocation should be generated
fn test_scope_based_deallocation() {
    let options = CompileOptions {
        input: "tests/rc_dealloc_test.clara".to_string(),
        output: "test_scope_output".to_string(),
        verify: true,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: false,
    };

    let result = compile_module(&options);
    assert!(result.is_ok(), "Compilation should succeed");

    // Read generated WAT file
    let wat_content = fs::read_to_string("test_scope_output.wat")
        .expect("Should generate WAT file");

    // Check for __rc_decrement call at function end
    // In test_scope_deallocation function, arr should be deallocated at scope end
    assert!(
        wat_content.contains("call $__rc_decrement"),
        "Should call __rc_decrement for owned variables at scope end"
    );

    // Cleanup
    let _ = fs::remove_file("test_scope_output.wat");
    let _ = fs::remove_file("test_scope_output.wasm");
}

#[test]
#[ignore] // TDD RED Phase 3: Will pass when move optimization is implemented
fn test_move_has_no_rc_overhead() {
    let options = CompileOptions {
        input: "tests/rc_dealloc_test.clara".to_string(),
        output: "test_move_output".to_string(),
        verify: true,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: false,
    };

    let result = compile_module(&options);
    assert!(result.is_ok(), "Compilation should succeed");

    // Read generated WAT file
    let wat_content = fs::read_to_string("test_move_output.wat")
        .expect("Should generate WAT file");

    // In test_move_no_rc_change, the move from arr1 to arr2 should NOT
    // call __rc_increment (zero-cost move)
    // We'll verify that the number of RC calls is minimal

    let rc_increment_count = wat_content.matches("call $__rc_increment").count();

    // Move should not increment RC
    // Only deallocations should happen (arr2 at end of scope)
    assert_eq!(
        rc_increment_count, 0,
        "Move operations should not increment reference count (zero-cost abstraction)"
    );

    // Cleanup
    let _ = fs::remove_file("test_move_output.wat");
    let _ = fs::remove_file("test_move_output.wasm");
}

#[test]
#[ignore] // TDD RED Phase 3: Will pass when memory layout is correct
fn test_rc_memory_layout() {
    // This test verifies that allocated arrays have the correct memory layout:
    // [refcount: i32][magic: i32][length: i32][data...]

    let options = CompileOptions {
        input: "tests/rc_dealloc_test.clara".to_string(),
        output: "test_memory_layout".to_string(),
        verify: true,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: false,
    };

    let result = compile_module(&options);
    assert!(result.is_ok(), "Compilation should succeed");

    // Read generated WAT file
    let wat_content = fs::read_to_string("test_memory_layout.wat")
        .expect("Should generate WAT file");

    // Check that __array_new allocates with RC header
    // Should allocate: 4 (rc) + 4 (magic) + 4 (length) + (length * element_size)
    assert!(
        wat_content.contains("func $__array_new"),
        "Should have __array_new function with RC support"
    );

    // Cleanup
    let _ = fs::remove_file("test_memory_layout.wat");
    let _ = fs::remove_file("test_memory_layout.wasm");
}
