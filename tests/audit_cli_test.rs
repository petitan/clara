// Audit Reader CLI Integration Tests - TDD RED phase
// Tests for standalone CLI binary that reads audit logs from binary files

use std::fs;
use std::process::Command;

#[test]
fn test_audit_reader_table_output() {
    // Create mock binary audit log file (2 entries, 24 bytes)
    let mock_data: Vec<u8> = vec![
        // Entry 1: PRECONDITION, func 0, OK
        2, 0, 0, 0,
        0, 0, 0, 0,
        0, 0, 0, 0,
        // Entry 2: POSTCONDITION, func 0, OK
        3, 0, 0, 0,
        0, 0, 0, 0,
        0, 0, 0, 0,
    ];

    fs::write("test_audit.log", &mock_data).unwrap();

    // Run audit-reader CLI
    let output = Command::new("./target/release/audit-reader")
        .arg("test_audit.log")
        .output()
        .expect("Failed to execute audit-reader");

    let stdout = String::from_utf8_lossy(&output.stdout);

    // Check for table headers
    assert!(stdout.contains("Type") || stdout.contains("TYPE"));
    assert!(stdout.contains("Function") || stdout.contains("FUNCTION"));
    assert!(stdout.contains("Status") || stdout.contains("STATUS"));

    // Check for data
    assert!(stdout.contains("PRECONDITION"));
    assert!(stdout.contains("POSTCONDITION"));
    assert!(stdout.contains("func_0"));
    assert!(stdout.contains("OK"));

    // Cleanup
    fs::remove_file("test_audit.log").ok();
}

#[test]
fn test_audit_reader_json_output() {
    // Create mock binary audit log file (1 entry, 12 bytes)
    let mock_data: Vec<u8> = vec![
        2, 0, 0, 0,  // PRECONDITION
        1, 0, 0, 0,  // func_id = 1
        0, 0, 0, 0,  // OK
    ];

    fs::write("test_audit_json.log", &mock_data).unwrap();

    // Run audit-reader with --json flag
    let output = Command::new("./target/release/audit-reader")
        .args(&["test_audit_json.log", "--json"])
        .output()
        .expect("Failed to execute audit-reader");

    let stdout = String::from_utf8_lossy(&output.stdout);

    // Should be valid JSON
    assert!(stdout.contains("{") && stdout.contains("}"));
    assert!(stdout.contains("\"type\"") || stdout.contains("\"entry_type\""));
    assert!(stdout.contains("\"func_id\""));
    assert!(stdout.contains("\"status\""));

    // Cleanup
    fs::remove_file("test_audit_json.log").ok();
}

#[test]
fn test_audit_reader_statistics() {
    // Create mock audit log with mixed results (3 entries, 36 bytes)
    let mock_data: Vec<u8> = vec![
        // Entry 1: PRECONDITION, func 0, OK
        2, 0, 0, 0,
        0, 0, 0, 0,
        0, 0, 0, 0,
        // Entry 2: POSTCONDITION, func 0, FAIL
        3, 0, 0, 0,
        0, 0, 0, 0,
        1, 0, 0, 0,
        // Entry 3: PRECONDITION, func 1, OK
        2, 0, 0, 0,
        1, 0, 0, 0,
        0, 0, 0, 0,
    ];

    fs::write("test_audit_stats.log", &mock_data).unwrap();

    // Run audit-reader
    let output = Command::new("./target/release/audit-reader")
        .arg("test_audit_stats.log")
        .output()
        .expect("Failed to execute audit-reader");

    let stdout = String::from_utf8_lossy(&output.stdout);

    // Check for statistics
    assert!(stdout.contains("Statistics") || stdout.contains("STATISTICS") || stdout.contains("Summary"));
    assert!(stdout.contains("Total") || stdout.contains("TOTAL"));
    assert!(stdout.contains("3") || stdout.contains("entries")); // 3 entries total

    // Should show OK/FAIL counts
    let has_ok_count = stdout.contains("OK: 2") || stdout.contains("Passed: 2");
    let has_fail_count = stdout.contains("FAIL: 1") || stdout.contains("Failed: 1");

    assert!(has_ok_count || has_fail_count, "Should display OK/FAIL statistics");

    // Cleanup
    fs::remove_file("test_audit_stats.log").ok();
}

#[test]
fn test_audit_reader_empty_file() {
    // Create empty audit log file
    fs::write("test_audit_empty.log", &[]).unwrap();

    // Run audit-reader
    let output = Command::new("./target/release/audit-reader")
        .arg("test_audit_empty.log")
        .output()
        .expect("Failed to execute audit-reader");

    let stdout = String::from_utf8_lossy(&output.stdout);
    let stderr = String::from_utf8_lossy(&output.stderr);
    let combined = format!("{}{}", stdout, stderr);

    // Should handle empty file gracefully
    assert!(
        combined.contains("empty") ||
        combined.contains("No audit entries") ||
        combined.contains("0 entries") ||
        combined.contains("Total Entries:    0")
    );

    // Cleanup
    fs::remove_file("test_audit_empty.log").ok();
}
