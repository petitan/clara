use clara_compiler::{compile_module, CompileOptions};
use std::fs;
use wasmparser::{Parser, Payload};

/// Test: Deterministic hash - same code should produce same hash
#[test]
fn test_deterministic_function_hash() {
    let clara_code = r#"{
        "module": "Test.Audit",
        "imports": [],
        "structs": [],
        "functions": [{
            "visibility": "public",
            "name": "add",
            "params": [
                {"name": "a", "type": "int32"},
                {"name": "b", "type": "int32"}
            ],
            "returns": "int32",
            "requires": [
                {"condition": {"operation": "greater_equal", "operands": ["a", 0]}}
            ],
            "ensures": [
                {"condition": {"operation": "equal",
                               "operands": ["result", {"operation": "add", "operands": ["a", "b"]}]}}
            ],
            "body": [{
                "statement": "return",
                "value": {"operation": "add", "operands": ["a", "b"]}
            }]
        }]
    }"#;

    // Write test file
    fs::write("test_audit.clara", clara_code).unwrap();

    // Compile with audit trail enabled
    let options = CompileOptions {
        input: "test_audit.clara".to_string(),
        output: "test_audit".to_string(),
        verify: true,
        contracts: "all".to_string(),
        verbose: false,
        audit_trail: true,  // NEW FLAG
    };

    let result = compile_module(&options).unwrap();

    // Hash should be deterministic
    assert!(result.audit_hash.is_some(), "Audit hash should be present");
    let hash1 = result.audit_hash.clone().unwrap();

    // Compile again - should get same hash
    let result2 = compile_module(&options).unwrap();
    let hash2 = result2.audit_hash.unwrap();

    assert_eq!(hash1, hash2, "Hash should be deterministic");

    // Cleanup
    fs::remove_file("test_audit.clara").ok();
    fs::remove_file("test_audit.wat").ok();
    fs::remove_file("test_audit.wasm").ok();
}

/// Test: Hash changes when code changes
#[test]
fn test_hash_changes_with_code() {
    let clara_code1 = r#"{
        "module": "Test",
        "imports": [],
        "structs": [],
        "functions": [{
            "visibility": "public",
            "name": "add",
            "params": [{"name": "a", "type": "int32"}, {"name": "b", "type": "int32"}],
            "returns": "int32",
            "ensures": [{"condition": {"operation": "greater_equal", "operands": ["result", 0]}}],
            "body": [{"statement": "return", "value": {"operation": "add", "operands": ["a", "b"]}}]
        }]
    }"#;

    let clara_code2 = r#"{
        "module": "Test",
        "imports": [],
        "structs": [],
        "functions": [{
            "visibility": "public",
            "name": "add",
            "params": [{"name": "a", "type": "int32"}, {"name": "b", "type": "int32"}],
            "returns": "int32",
            "ensures": [{"condition": {"operation": "greater_equal", "operands": ["result", 0]}}],
            "body": [{"statement": "return", "value": {"operation": "multiply", "operands": ["a", "b"]}}]
        }]
    }"#;

    fs::write("test1.clara", clara_code1).unwrap();
    fs::write("test2.clara", clara_code2).unwrap();

    let options1 = CompileOptions {
        input: "test1.clara".to_string(),
        output: "test1".to_string(),
        verify: false,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: true,
    };

    let options2 = CompileOptions {
        input: "test2.clara".to_string(),
        output: "test2".to_string(),
        verify: false,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: true,
    };

    let hash1 = compile_module(&options1).unwrap().audit_hash.unwrap();
    let hash2 = compile_module(&options2).unwrap().audit_hash.unwrap();

    assert_ne!(hash1, hash2, "Different code should have different hash");

    // Cleanup
    fs::remove_file("test1.clara").ok();
    fs::remove_file("test1.wat").ok();
    fs::remove_file("test1.wasm").ok();
    fs::remove_file("test2.clara").ok();
    fs::remove_file("test2.wat").ok();
    fs::remove_file("test2.wasm").ok();
}

/// Test: Contract changes affect hash
#[test]
fn test_contract_changes_hash() {
    let with_contract = r#"{
        "module": "Test",
        "imports": [],
        "structs": [],
        "functions": [{
            "visibility": "public",
            "name": "divide",
            "params": [{"name": "a", "type": "int32"}, {"name": "b", "type": "int32"}],
            "returns": "int32",
            "requires": [{"condition": {"operation": "not_equal", "operands": ["b", 0]}}],
            "body": [{"statement": "return", "value": {"operation": "divide", "operands": ["a", "b"]}}]
        }]
    }"#;

    let without_contract = r#"{
        "module": "Test",
        "imports": [],
        "structs": [],
        "functions": [{
            "visibility": "public",
            "name": "divide",
            "params": [{"name": "a", "type": "int32"}, {"name": "b", "type": "int32"}],
            "returns": "int32",
            "ensures": [{"condition": {"operation": "greater_equal", "operands": ["result", 0]}}],
            "body": [{"statement": "return", "value": {"operation": "divide", "operands": ["a", "b"]}}]
        }]
    }"#;

    fs::write("with.clara", with_contract).unwrap();
    fs::write("without.clara", without_contract).unwrap();

    let opts_with = CompileOptions {
        input: "with.clara".to_string(),
        output: "with".to_string(),
        verify: false,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: true,
    };

    let opts_without = CompileOptions {
        input: "without.clara".to_string(),
        output: "without".to_string(),
        verify: false,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: true,
    };

    let hash_with = compile_module(&opts_with).unwrap().audit_hash.unwrap();
    let hash_without = compile_module(&opts_without).unwrap().audit_hash.unwrap();

    assert_ne!(hash_with, hash_without, "Contract changes should affect hash");

    // Cleanup
    fs::remove_file("with.clara").ok();
    fs::remove_file("with.wat").ok();
    fs::remove_file("with.wasm").ok();
    fs::remove_file("without.clara").ok();
    fs::remove_file("without.wat").ok();
    fs::remove_file("without.wasm").ok();
}

/// Test: WASM binary contains audit hash in custom section
#[test]
fn test_wasm_contains_audit_hash() {
    let clara_code = r#"{
        "module": "Test.WASMAudit",
        "imports": [],
        "structs": [],
        "functions": [{
            "visibility": "public",
            "name": "simple",
            "params": [],
            "returns": "int32",
            "ensures": [{"condition": {"operation": "greater_equal", "operands": ["result", 0]}}],
            "body": [{
                "statement": "declare",
                "name": "x",
                "type": "int32",
                "value": 42
            }, {
                "statement": "return",
                "value": "x"
            }]
        }]
    }"#;

    fs::write("test_wasm_audit.clara", clara_code).unwrap();

    let options = CompileOptions {
        input: "test_wasm_audit.clara".to_string(),
        output: "test_wasm_audit".to_string(),
        verify: false,
        contracts: "off".to_string(),
        verbose: false,
        audit_trail: true,
    };

    let result = compile_module(&options).unwrap();
    assert!(result.success, "Compilation should succeed");
    assert!(result.audit_hash.is_some(), "Audit hash should be present");

    let expected_hash = result.audit_hash.unwrap();

    // Read WASM binary
    let wasm_bytes = fs::read("test_wasm_audit.wasm").expect("WASM file should exist");

    // Parse WASM and find custom section
    let parser = Parser::new(0);
    let mut found_audit_section = false;
    let mut found_hash = String::new();

    for payload in parser.parse_all(&wasm_bytes) {
        match payload.unwrap() {
            Payload::CustomSection(reader) => {
                if reader.name() == "clara_audit" {
                    found_audit_section = true;
                    // Hash is stored as UTF-8 string in custom section
                    found_hash = String::from_utf8_lossy(reader.data()).to_string();
                }
            }
            _ => {}
        }
    }

    assert!(found_audit_section, "WASM should contain 'clara_audit' custom section");
    assert_eq!(found_hash, expected_hash, "Custom section hash should match computed hash");

    // Cleanup
    fs::remove_file("test_wasm_audit.clara").ok();
    fs::remove_file("test_wasm_audit.wat").ok();
    fs::remove_file("test_wasm_audit.wasm").ok();
}

/// Test: Audit hash is displayed in CLI summary when audit flag is enabled
#[test]
fn test_audit_hash_displayed_in_summary() {
    use std::process::Command;

    let clara_code = r#"{
        "module": "Test.CLI",
        "imports": [],
        "structs": [],
        "functions": [{
            "visibility": "public",
            "name": "test_func",
            "params": [{"name": "x", "type": "number"}],
            "returns": "number",
            "requires": [{"condition": {"operation": "greater_equal", "operands": ["x", 0.0]}}],
            "ensures": [{"condition": {"operation": "greater_equal", "operands": ["result", "x"]}}],
            "body": [{
                "statement": "return",
                "value": {"operation": "add", "operands": ["x", 21.0]}
            }]
        }]
    }"#;

    fs::write("test_cli_audit.clara", clara_code).unwrap();

    // Compile with audit flag (contracts off to avoid verification issues in test)
    let output = Command::new("./target/release/clara")
        .args(&["test_cli_audit.clara", "-o", "test_cli_audit", "--contracts", "off", "--audit"])
        .output()
        .expect("Failed to execute clara");

    let stdout = String::from_utf8_lossy(&output.stdout);
    let stderr = String::from_utf8_lossy(&output.stderr);
    let combined = format!("{}{}", stdout, stderr);

    // Check that audit hash is displayed
    assert!(combined.contains("AUDIT TRAIL") || combined.contains("Audit") || combined.contains("SHA256"),
            "Output should mention audit trail. Output:\n{}", combined);

    // Check for 64-character hex hash (SHA256)
    let has_hash = combined.lines().any(|line| {
        line.chars().filter(|c| c.is_ascii_hexdigit()).count() >= 64
    });

    assert!(has_hash, "Output should contain 64-character SHA256 hash. Output:\n{}", combined);

    // Cleanup
    fs::remove_file("test_cli_audit.clara").ok();
    fs::remove_file("test_cli_audit.wat").ok();
    fs::remove_file("test_cli_audit.wasm").ok();
}

/// Test: Audit hash is NOT displayed when audit flag is disabled
#[test]
fn test_audit_hash_not_displayed_without_flag() {
    use std::process::Command;

    let clara_code = r#"{
        "module": "Test.NoAudit",
        "imports": [],
        "structs": [],
        "functions": [{
            "visibility": "public",
            "name": "test_func",
            "params": [{"name": "x", "type": "number"}],
            "returns": "number",
            "requires": [{"condition": {"operation": "greater_equal", "operands": ["x", 0.0]}}],
            "ensures": [{"condition": {"operation": "greater_equal", "operands": ["result", "x"]}}],
            "body": [{
                "statement": "return",
                "value": {"operation": "add", "operands": ["x", 21.0]}
            }]
        }]
    }"#;

    fs::write("test_no_audit.clara", clara_code).unwrap();

    // Compile WITHOUT audit flag
    let output = Command::new("./target/release/clara")
        .args(&["test_no_audit.clara", "-o", "test_no_audit", "--contracts", "off"])
        .output()
        .expect("Failed to execute clara");

    let stdout = String::from_utf8_lossy(&output.stdout);
    let stderr = String::from_utf8_lossy(&output.stderr);
    let combined = format!("{}{}", stdout, stderr);

    // Audit section should NOT appear
    assert!(!combined.contains("AUDIT TRAIL"),
            "Output should not contain audit trail section when flag is disabled");

    // Cleanup
    fs::remove_file("test_no_audit.clara").ok();
    fs::remove_file("test_no_audit.wat").ok();
    fs::remove_file("test_no_audit.wasm").ok();
}
