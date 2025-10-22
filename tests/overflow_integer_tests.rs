use std::process::Command;
use std::fs;

fn compile_clara(input: &str, output: &str) -> bool {
    let status = Command::new("./target/release/clara")
        .args(&[input, "-o", output, "--contracts", "all"])
        .status()
        .expect("Failed to run clara compiler");
    status.success()
}

fn run_wasm_expect_trap(wasm_file: &str) -> bool {
    let output = Command::new("wasmtime")
        .arg(wasm_file)
        .output()
        .expect("Failed to run wasmtime");

    // Should trap (exit code != 0)
    if output.status.success() {
        return false;
    }

    // Should contain "unreachable" or "trap" in stderr
    let stderr = String::from_utf8_lossy(&output.stderr);
    stderr.contains("unreachable") || stderr.contains("trap")
}

fn run_wasm_expect_success(wasm_file: &str) -> bool {
    let output = Command::new("wasmtime")
        .arg(wasm_file)
        .output()
        .expect("Failed to run wasmtime");

    output.status.success()
}

#[test]
fn test_compilation_succeeds() {
    // Build compiler first
    let build = Command::new("cargo")
        .args(&["build", "--release"])
        .status()
        .expect("Failed to build compiler");
    assert!(build.success(), "Compiler build failed");

    // Compile test file
    assert!(
        compile_clara("tests/overflow_integer_test.clara", "test_overflow_int"),
        "Compilation should succeed"
    );

    // Check WASM file exists
    assert!(
        fs::metadata("test_overflow_int.wasm").is_ok(),
        "WASM file should be generated"
    );
}

#[test]
fn test_i32_safe_operations_work() {
    compile_clara("tests/overflow_integer_test.clara", "test_overflow_int");

    // The _start function calls test_i32_safe which does 100 + 200
    // This should succeed (no overflow)
    assert!(
        run_wasm_expect_success("test_overflow_int.wasm"),
        "Safe integer operations should succeed"
    );
}

// NOTE: These tests will FAIL until overflow checking is implemented!
// This is intentional (TDD RED phase)

#[test]
#[ignore] // Will enable after implementing overflow checks
fn test_i32_add_overflow_should_trap() {
    compile_clara("tests/overflow_integer_test.clara", "test_overflow_int");

    // TODO: Need to modify CLARA to support running specific functions
    // For now, we'll test this manually
    // Expected: trap on i32::MAX + 1
}

#[test]
#[ignore] // Will enable after implementing overflow checks
fn test_i32_div_zero_should_trap() {
    // Expected: trap on division by zero
}
