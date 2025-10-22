use clara_compiler::{Compiler, ContractMode};
use std::fs;
use std::path::Path;

#[test]
fn test_if_statement() {
    let input = "tests/if_test.clara";
    let expected_wat = fs::read_to_string("tests/if_test.expected.wat")
        .expect("Expected WAT file not found");

    // Compile
    let mut compiler = Compiler::new(false, ContractMode::All, false, false); // non-verbose, no verify, no audit
    let output = Path::new("test_if_output");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "Compilation should succeed");
    assert!(result.unwrap(), "Compilation should return true");

    // Check generated WAT
    let generated_wat = fs::read_to_string("test_if_output.wat")
        .expect("Generated WAT file not found");

    assert_eq!(
        normalize_wat(&generated_wat),
        normalize_wat(&expected_wat),
        "Generated WAT doesn't match expected"
    );

    // Cleanup
    let _ = fs::remove_file("test_if_output.wat");
    let _ = fs::remove_file("test_if_output.wasm");
}

#[test]
fn test_while_loop() {
    let input = "tests/while_test.clara";
    let expected_wat = fs::read_to_string("tests/while_test.expected.wat")
        .expect("Expected WAT file not found");

    // Compile
    let mut compiler = Compiler::new(false, ContractMode::All, false, false);
    let output = Path::new("test_while_output");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "Compilation should succeed");
    assert!(result.unwrap(), "Compilation should return true");

    // Check generated WAT
    let generated_wat = fs::read_to_string("test_while_output.wat")
        .expect("Generated WAT file not found");

    assert_eq!(
        normalize_wat(&generated_wat),
        normalize_wat(&expected_wat),
        "Generated WAT doesn't match expected"
    );

    // Cleanup
    let _ = fs::remove_file("test_while_output.wat");
    let _ = fs::remove_file("test_while_output.wasm");
}

#[test]
fn test_for_loop() {
    let input = "tests/for_test.clara";
    let expected_wat = fs::read_to_string("tests/for_test.expected.wat")
        .expect("Expected WAT file not found");

    // Compile
    let mut compiler = Compiler::new(false, ContractMode::All, false, false);
    let output = Path::new("test_for_output");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "Compilation should succeed");
    assert!(result.unwrap(), "Compilation should return true");

    // Check generated WAT
    let generated_wat = fs::read_to_string("test_for_output.wat")
        .expect("Generated WAT file not found");

    assert_eq!(
        normalize_wat(&generated_wat),
        normalize_wat(&expected_wat),
        "Generated WAT doesn't match expected"
    );

    // Cleanup
    let _ = fs::remove_file("test_for_output.wat");
    let _ = fs::remove_file("test_for_output.wasm");
}

#[test]
fn test_fibonacci() {
    let input = "tests/fibonacci_test.clara";
    let expected_wat = fs::read_to_string("tests/fibonacci_test.expected.wat")
        .expect("Expected WAT file not found");

    // Compile
    let mut compiler = Compiler::new(false, ContractMode::All, false, false);
    let output = Path::new("test_fibonacci_output");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "Compilation should succeed");
    assert!(result.unwrap(), "Compilation should return true");

    // Check generated WAT
    let generated_wat = fs::read_to_string("test_fibonacci_output.wat")
        .expect("Generated WAT file not found");

    assert_eq!(
        normalize_wat(&generated_wat),
        normalize_wat(&expected_wat),
        "Generated WAT doesn't match expected"
    );

    // Cleanup
    let _ = fs::remove_file("test_fibonacci_output.wat");
    let _ = fs::remove_file("test_fibonacci_output.wasm");
}

#[test]
fn test_bool_ops() {
    let input = "tests/bool_ops_test.clara";
    let expected_wat = fs::read_to_string("tests/bool_ops_test.expected.wat")
        .expect("Expected WAT file not found");

    // Compile
    let mut compiler = Compiler::new(false, ContractMode::All, false, false);
    let output = Path::new("test_bool_ops_output");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "Compilation should succeed");
    assert!(result.unwrap(), "Compilation should return true");

    // Check generated WAT
    let generated_wat = fs::read_to_string("test_bool_ops_output.wat")
        .expect("Generated WAT file not found");

    assert_eq!(
        normalize_wat(&generated_wat),
        normalize_wat(&expected_wat),
        "Generated WAT doesn't match expected"
    );

    // Cleanup
    let _ = fs::remove_file("test_bool_ops_output.wat");
    let _ = fs::remove_file("test_bool_ops_output.wasm");
}

#[test]
fn test_multi_declare() {
    let input = "tests/multi_declare_test.clara";
    let expected_wat = fs::read_to_string("tests/multi_declare_test.expected.wat")
        .expect("Expected WAT file not found");

    // Compile
    let mut compiler = Compiler::new(false, ContractMode::All, false, false);
    let output = Path::new("test_multi_declare_output");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "Compilation should succeed");
    assert!(result.unwrap(), "Compilation should return true");

    // Check generated WAT
    let generated_wat = fs::read_to_string("test_multi_declare_output.wat")
        .expect("Generated WAT file not found");

    assert_eq!(
        normalize_wat(&generated_wat),
        normalize_wat(&expected_wat),
        "Generated WAT doesn't match expected"
    );

    // Cleanup
    let _ = fs::remove_file("test_multi_declare_output.wat");
    let _ = fs::remove_file("test_multi_declare_output.wasm");
}

#[test]
fn test_contracts() {
    let input = "tests/contracts_test.clara";
    let expected_wat = fs::read_to_string("tests/contracts_test.expected.wat")
        .expect("Expected WAT file not found");

    // Compile with contracts enabled
    let mut compiler = Compiler::new(false, ContractMode::All, false, false);
    let output = Path::new("test_contracts_output");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "Compilation should succeed");
    assert!(result.unwrap(), "Compilation should return true");

    // Check generated WAT
    let generated_wat = fs::read_to_string("test_contracts_output.wat")
        .expect("Generated WAT file not found");

    assert_eq!(
        normalize_wat(&generated_wat),
        normalize_wat(&expected_wat),
        "Generated WAT doesn't match expected"
    );

    // Cleanup
    let _ = fs::remove_file("test_contracts_output.wat");
    let _ = fs::remove_file("test_contracts_output.wasm");
}

/// Normalize WAT by removing extra whitespace and empty lines
fn normalize_wat(wat: &str) -> String {
    wat.lines()
        .map(|line| line.trim())
        .filter(|line| !line.is_empty())
        .collect::<Vec<_>>()
        .join("\n")
}

#[test]
fn test_break_continue() {
    let input = "tests/break_continue_test.clara";
    let expected_wat = fs::read_to_string("tests/break_continue_test.expected.wat")
        .expect("Expected WAT file not found");

    // Compile
    let mut compiler = Compiler::new(false, ContractMode::All, false, false);
    let output = Path::new("test_break_continue_output");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "Compilation should succeed");
    assert!(result.unwrap(), "Compilation should return true");

    // Check generated WAT
    let generated_wat = fs::read_to_string("test_break_continue_output.wat")
        .expect("Generated WAT file not found");

    assert_eq!(
        normalize_wat(&generated_wat),
        normalize_wat(&expected_wat),
        "Generated WAT doesn't match expected"
    );

    // Cleanup
    let _ = fs::remove_file("test_break_continue_output.wat");
    let _ = fs::remove_file("test_break_continue_output.wasm");
}

#[test]
fn test_nested_calls() {
    let input = "tests/nested_calls_test.clara";
    let expected_wat = fs::read_to_string("tests/nested_calls_test.expected.wat")
        .expect("Expected WAT file not found");

    // Compile
    let mut compiler = Compiler::new(false, ContractMode::All, false, false);
    let output = Path::new("test_nested_calls_output");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "Compilation should succeed");
    assert!(result.unwrap(), "Compilation should return true");

    // Check generated WAT
    let generated_wat = fs::read_to_string("test_nested_calls_output.wat")
        .expect("Generated WAT file not found");

    assert_eq!(
        normalize_wat(&generated_wat),
        normalize_wat(&expected_wat),
        "Generated WAT doesn't match expected"
    );

    // Cleanup
    let _ = fs::remove_file("test_nested_calls_output.wat");
    let _ = fs::remove_file("test_nested_calls_output.wasm");
}

#[test]
fn test_arrays() {
    let input = "tests/arrays_test.clara";
    let expected_wat = fs::read_to_string("tests/arrays_test.expected.wat")
        .expect("Expected WAT file not found");

    // Compile
    let mut compiler = Compiler::new(false, ContractMode::All, false, false);
    let output = Path::new("test_arrays_output");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "Compilation should succeed");
    assert!(result.unwrap(), "Compilation should return true");

    // Check generated WAT
    let generated_wat = fs::read_to_string("test_arrays_output.wat")
        .expect("Generated WAT file not found");

    assert_eq!(
        normalize_wat(&generated_wat),
        normalize_wat(&expected_wat),
        "Generated WAT doesn't match expected"
    );

    // Cleanup
    let _ = fs::remove_file("test_arrays_output.wat");
    let _ = fs::remove_file("test_arrays_output.wasm");
}

#[test]
fn test_contract_modes() {
    let input = "tests/contracts_test.clara";

    // Test OFF mode - no contracts
    let mut compiler_off = Compiler::new(false, ContractMode::Off, false, false);
    let output_off = Path::new("test_contracts_off");
    let result = compiler_off.compile(Path::new(input), Some(output_off));
    assert!(result.is_ok(), "Compilation with contracts=off should succeed");
    let wat_off = fs::read_to_string("test_contracts_off.wat")
        .expect("Generated WAT file not found");

    // Should not contain contract checks (but runtime may have unreachable for bounds checking)
    assert!(!wat_off.contains("Contract violation"), "OFF mode should not generate contract checks");
    assert!(!wat_off.contains("PRECONDITION"), "OFF mode should not have precondition comments");
    assert!(!wat_off.contains("POSTCONDITION"), "OFF mode should not have postcondition comments");

    // Test ENTRY mode - only preconditions
    let mut compiler_entry = Compiler::new(false, ContractMode::Entry, false, false);
    let output_entry = Path::new("test_contracts_entry");
    let result = compiler_entry.compile(Path::new(input), Some(output_entry));
    assert!(result.is_ok(), "Compilation with contracts=entry should succeed");
    let wat_entry = fs::read_to_string("test_contracts_entry.wat")
        .expect("Generated WAT file not found");

    // Should contain preconditions but not postconditions
    assert!(wat_entry.contains("PRECONDITION"), "ENTRY mode should have preconditions");
    assert!(!wat_entry.contains("POSTCONDITION"), "ENTRY mode should not have postconditions");

    // Count contract violation unreachable instructions (should be fewer than ALL mode)
    let unreachable_count_entry = wat_entry.matches("Contract violation").count();

    // Test ALL mode - all contracts
    let mut compiler_all = Compiler::new(false, ContractMode::All, false, false);
    let output_all = Path::new("test_contracts_all");
    let result = compiler_all.compile(Path::new(input), Some(output_all));
    assert!(result.is_ok(), "Compilation with contracts=all should succeed");
    let wat_all = fs::read_to_string("test_contracts_all.wat")
        .expect("Generated WAT file not found");

    // Should contain both preconditions and postconditions
    assert!(wat_all.contains("PRECONDITION"), "ALL mode should have preconditions");
    assert!(wat_all.contains("POSTCONDITION"), "ALL mode should have postconditions");

    let unreachable_count_all = wat_all.matches("Contract violation").count();

    // ALL mode should have more checks than ENTRY mode
    assert!(unreachable_count_all > unreachable_count_entry,
        "ALL mode should have more contract checks than ENTRY mode");

    // Cleanup
    let _ = fs::remove_file("test_contracts_off.wat");
    let _ = fs::remove_file("test_contracts_off.wasm");
    let _ = fs::remove_file("test_contracts_entry.wat");
    let _ = fs::remove_file("test_contracts_entry.wasm");
    let _ = fs::remove_file("test_contracts_all.wat");
    let _ = fs::remove_file("test_contracts_all.wasm");
}

#[test]
fn test_strings() {
    let input = "tests/string_test.clara";

    // Compile
    let mut compiler = Compiler::new(false, ContractMode::All, false, false);
    let output = Path::new("test_string_output");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "Compilation should succeed");
    assert!(result.unwrap(), "Compilation should return true");

    // Check generated WAT exists and contains string data section
    let generated_wat = fs::read_to_string("test_string_output.wat")
        .expect("Generated WAT file not found");

    // Verify string data section exists
    assert!(generated_wat.contains(";; String Data Section"),
        "WAT should contain string data section");
    assert!(generated_wat.contains("hello_world"),
        "WAT should contain 'hello_world' string");
    assert!(generated_wat.contains("test_string"),
        "WAT should contain 'test_string' string");

    // Verify data section with proper format
    assert!(generated_wat.contains("(data (i32.const"),
        "WAT should have data section");

    // Cleanup
    let _ = fs::remove_file("test_string_output.wat");
    let _ = fs::remove_file("test_string_output.wasm");
}
