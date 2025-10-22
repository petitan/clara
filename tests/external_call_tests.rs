use clara_compiler::{Compiler, ContractMode};
use std::fs;
use std::path::Path;

#[test]
fn test_external_call_compilation() {
    let input = "tests/external_call_test.clara";

    // Compile (contracts off to avoid int32/float64 literal type mismatch in comparisons)
    let mut compiler = Compiler::new(false, ContractMode::Off, false, false);
    let output = Path::new("test_external_call_output");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "Compilation should succeed");
    assert!(result.unwrap(), "Compilation should return true");

    // Check generated WAT
    let generated_wat = fs::read_to_string("test_external_call_output.wat")
        .expect("Generated WAT file not found");

    // Verify WASI imports are present
    assert!(generated_wat.contains("import \"wasi_snapshot_preview1\" \"fd_write\""),
        "WAT should import fd_write from WASI");
    assert!(generated_wat.contains("import \"wasi_snapshot_preview1\" \"fd_read\""),
        "WAT should import fd_read from WASI");
    assert!(generated_wat.contains("import \"wasi_snapshot_preview1\" \"random_get\""),
        "WAT should import random_get from WASI");

    // Verify external calls are generated
    assert!(generated_wat.contains("call $fd_write"),
        "WAT should contain call to fd_write");
    assert!(generated_wat.contains("call $fd_read"),
        "WAT should contain call to fd_read");
    assert!(generated_wat.contains("call $random_get"),
        "WAT should contain call to random_get");

    // Verify external call comments are present
    assert!(generated_wat.contains(";; External call: wasi_snapshot_preview1::fd_write"),
        "WAT should contain external call comment for fd_write");
    assert!(generated_wat.contains(";; External call: wasi_snapshot_preview1::fd_read"),
        "WAT should contain external call comment for fd_read");
    assert!(generated_wat.contains(";; External call: wasi_snapshot_preview1::random_get"),
        "WAT should contain external call comment for random_get");

    // Verify function signatures
    assert!(generated_wat.contains("func $fd_write (param i32 i32 i32 i32) (result i32)"),
        "WAT should have correct fd_write signature");
    assert!(generated_wat.contains("func $fd_read (param i32 i32 i32 i32) (result i32)"),
        "WAT should have correct fd_read signature");
    assert!(generated_wat.contains("func $random_get (param i32 i32) (result i32)"),
        "WAT should have correct random_get signature");

    // Cleanup
    let _ = fs::remove_file("test_external_call_output.wat");
    let _ = fs::remove_file("test_external_call_output.wasm");
}

#[test]
fn test_external_call_examples() {
    // Test tty_echo example
    let input = "examples/tty_echo.clara";
    let mut compiler = Compiler::new(false, ContractMode::Off, false, false);
    let output = Path::new("test_tty_echo_output");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "tty_echo compilation should succeed");
    assert!(result.unwrap(), "tty_echo compilation should return true");

    let generated_wat = fs::read_to_string("test_tty_echo_output.wat")
        .expect("Generated WAT file not found");

    assert!(generated_wat.contains("call $fd_write"),
        "tty_echo WAT should contain fd_write call");

    let _ = fs::remove_file("test_tty_echo_output.wat");
    let _ = fs::remove_file("test_tty_echo_output.wasm");

    // Test external_call_demo example
    let input = "examples/external_call_demo.clara";
    let mut compiler = Compiler::new(false, ContractMode::Off, false, false);
    let output = Path::new("test_demo_output");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "external_call_demo compilation should succeed");
    assert!(result.unwrap(), "external_call_demo compilation should return true");

    let generated_wat = fs::read_to_string("test_demo_output.wat")
        .expect("Generated WAT file not found");

    assert!(generated_wat.contains("call $fd_write"),
        "demo WAT should contain fd_write call");
    assert!(generated_wat.contains("call $fd_read"),
        "demo WAT should contain fd_read call");

    let _ = fs::remove_file("test_demo_output.wat");
    let _ = fs::remove_file("test_demo_output.wasm");
}
