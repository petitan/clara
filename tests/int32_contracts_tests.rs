use clara_compiler::{Compiler, ContractMode};
use std::fs;
use std::path::Path;
use std::process::Command;

#[test]
fn test_int32_contracts_generate_valid_wat() {
    let input = "tests/int32_contracts_test.clara";

    // Compile with all contracts
    let mut compiler = Compiler::new(false, ContractMode::All, false, false);
    let output = Path::new("test_int32_contracts_output");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "Compilation should succeed");
    assert!(result.unwrap(), "Compilation should return true");

    // Read generated WAT
    let wat_path = Path::new("test_int32_contracts_output.wat");
    let generated_wat = fs::read_to_string(wat_path)
        .expect("Generated WAT file not found");

    // CRITICAL: Verify int32-specific instructions are used
    assert!(generated_wat.contains("i32.const"),
        "Should use i32.const for int32 literals in contracts");

    assert!(generated_wat.contains("i32.lt_s") ||
           generated_wat.contains("i32.ge_s") ||
           generated_wat.contains("i32.gt_s") ||
           generated_wat.contains("i32.le_s") ||
           generated_wat.contains("i32.eq") ||
           generated_wat.contains("i32.ne"),
        "Should use i32 comparison instructions");

    // Verify NOT using f64 for int32 parameters
    let lines: Vec<&str> = generated_wat.lines().collect();
    for (i, line) in lines.iter().enumerate() {
        if line.contains("PRECONDITION") || line.contains("POSTCONDITION") {
            // Check next 10 lines for type consistency
            for j in i..std::cmp::min(i + 10, lines.len()) {
                let check_line = lines[j];
                // If we see f64.const 0 right after a contract comment, that's wrong
                if check_line.contains("local.get $") {
                    // Next line should be i32.const, not f64.const
                    if j + 1 < lines.len() {
                        let next_line = lines[j + 1];
                        if next_line.trim().starts_with("i32.const") ||
                           next_line.trim().starts_with("local.get") {
                            // Good! Using int32
                            continue;
                        }
                        if next_line.trim().starts_with("f64.const") {
                            panic!("Found f64.const after local.get in contract check at line {}: {}\n\
                                    This indicates int32 parameters being compared with f64 literals!",
                                   j + 1, next_line);
                        }
                    }
                }
            }
        }
    }

    // Verify WASM file was generated successfully
    let wasm_path = Path::new("test_int32_contracts_output.wasm");
    assert!(wasm_path.exists(), "WASM file should be generated");

    // If wat2wasm is available, verify WAT is valid
    if Command::new("wat2wasm").arg("--version").output().is_ok() {
        let status = Command::new("wat2wasm")
            .arg(wat_path)
            .arg("-o")
            .arg("/dev/null")
            .status();

        if let Ok(status) = status {
            assert!(status.success(),
                "Generated WAT must be valid (wat2wasm should succeed)");
        }
    }

    // Verify contract comments exist
    assert!(generated_wat.contains("PRECONDITION"), "Should have precondition checks");
    assert!(generated_wat.contains("POSTCONDITION"), "Should have postcondition checks");
    assert!(generated_wat.contains("Contract violation"), "Should have violation messages");

    // Verify specific contracts are present
    assert!(generated_wat.contains("Index must be non-negative"),
        "Should contain index validation message");
    assert!(generated_wat.contains("min must be <= max"),
        "Should contain min/max validation message");

    // Cleanup
    let _ = fs::remove_file("test_int32_contracts_output.wat");
    let _ = fs::remove_file("test_int32_contracts_output.wasm");
}

#[test]
fn test_int32_vs_f64_contract_instructions() {
    // Create a simple int32 test
    let int32_input = "tests/int32_contracts_test.clara";
    let mut compiler = Compiler::new(false, ContractMode::All, false, false);

    let int32_output = Path::new("test_int32_compare");
    let result = compiler.compile(Path::new(int32_input), Some(int32_output));
    assert!(result.is_ok());

    let int32_wat = fs::read_to_string("test_int32_compare.wat").unwrap();

    // Compare with f64 contracts
    let f64_input = "tests/contracts_test.clara";
    let f64_output = Path::new("test_f64_compare");
    let result = compiler.compile(Path::new(f64_input), Some(f64_output));
    assert!(result.is_ok());

    let f64_wat = fs::read_to_string("test_f64_compare.wat").unwrap();

    // int32 WAT should use i32 instructions
    assert!(int32_wat.contains("i32.const"),
        "int32 contracts should use i32.const");
    assert!(int32_wat.contains("i32.lt_s") || int32_wat.contains("i32.ge_s"),
        "int32 contracts should use i32 comparisons");

    // f64 WAT should use f64 instructions
    assert!(f64_wat.contains("f64.const"),
        "f64 contracts should use f64.const");
    assert!(f64_wat.contains("f64.lt") || f64_wat.contains("f64.ge"),
        "f64 contracts should use f64 comparisons");

    // int32 WAT should NOT use f64 in contracts
    let int32_contract_sections = extract_contract_sections(&int32_wat);
    for section in int32_contract_sections {
        assert!(!section.contains("f64.const") && !section.contains("f64.lt"),
            "int32 contracts should not use f64 instructions:\n{}", section);
    }

    // Cleanup
    let _ = fs::remove_file("test_int32_compare.wat");
    let _ = fs::remove_file("test_int32_compare.wasm");
    let _ = fs::remove_file("test_f64_compare.wat");
    let _ = fs::remove_file("test_f64_compare.wasm");
}

/// Extract contract check sections from WAT for detailed inspection
fn extract_contract_sections(wat: &str) -> Vec<String> {
    let lines: Vec<&str> = wat.lines().collect();
    let mut sections = Vec::new();

    for (i, line) in lines.iter().enumerate() {
        if line.contains("PRECONDITION") || line.contains("POSTCONDITION") {
            // Extract next 15 lines (typical contract check)
            let end = std::cmp::min(i + 15, lines.len());
            let section = lines[i..end].join("\n");
            sections.push(section);
        }
    }

    sections
}

#[test]
fn test_mixed_type_contracts() {
    // This test would catch if we accidentally use wrong type for any parameter
    // Future: create a test with int32, int64, float32, f64 all in one function

    // For now, just verify int32 works correctly
    let input = "tests/int32_contracts_test.clara";
    let mut compiler = Compiler::new(false, ContractMode::All, false, false);
    let output = Path::new("test_mixed_types");
    let result = compiler.compile(Path::new(input), Some(output));

    assert!(result.is_ok(), "Mixed type contracts should compile");

    let wat = fs::read_to_string("test_mixed_types.wat").unwrap();

    // Verify type consistency
    assert!(wat.contains("i32.const"), "Should have int32 constants");
    assert!(wat.contains("i32.lt_s") || wat.contains("i32.ge_s"),
        "Should have int32 comparisons");

    // Cleanup
    let _ = fs::remove_file("test_mixed_types.wat");
    let _ = fs::remove_file("test_mixed_types.wasm");
}
