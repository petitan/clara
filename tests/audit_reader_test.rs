// Audit Reader Unit Tests - TDD RED phase
// Tests for audit log parsing without requiring WASM runtime

#[test]
fn test_parse_single_audit_entry() {
    use clara_compiler::audit_reader::{AuditEntry, AuditType, AuditStatus};

    // Mock memory data (12 bytes for one entry)
    let mock_data: Vec<u8> = vec![
        2, 0, 0, 0,  // type = 2 (PRECONDITION)
        0, 0, 0, 0,  // func_id = 0
        0, 0, 0, 0,  // status = 0 (OK)
    ];

    let entry = AuditEntry::from_bytes(&mock_data, 0).expect("Should parse entry");

    assert_eq!(entry.entry_type, AuditType::Precondition);
    assert_eq!(entry.func_id, 0);
    assert_eq!(entry.status, AuditStatus::Ok);
}

#[test]
fn test_parse_multiple_audit_entries() {
    use clara_compiler::audit_reader::{AuditEntry, AuditType, AuditStatus};

    // Mock data for 2 entries (24 bytes)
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

    let entry1 = AuditEntry::from_bytes(&mock_data, 0).unwrap();
    let entry2 = AuditEntry::from_bytes(&mock_data, 12).unwrap();

    assert_eq!(entry1.entry_type, AuditType::Precondition);
    assert_eq!(entry2.entry_type, AuditType::Postcondition);
}

#[test]
fn test_audit_type_display() {
    use clara_compiler::audit_reader::AuditType;

    assert_eq!(format!("{}", AuditType::Precondition), "PRECONDITION");
    assert_eq!(format!("{}", AuditType::Postcondition), "POSTCONDITION");
}

#[test]
fn test_audit_status_display() {
    use clara_compiler::audit_reader::AuditStatus;

    assert_eq!(format!("{}", AuditStatus::Ok), "OK");
    assert_eq!(format!("{}", AuditStatus::Fail), "FAIL");
}

#[test]
fn test_parse_failed_contract() {
    use clara_compiler::audit_reader::{AuditEntry, AuditStatus};

    // Entry with FAIL status
    let mock_data: Vec<u8> = vec![
        2, 0, 0, 0,  // type = 2 (PRECONDITION)
        1, 0, 0, 0,  // func_id = 1
        1, 0, 0, 0,  // status = 1 (FAIL)
    ];

    let entry = AuditEntry::from_bytes(&mock_data, 0).unwrap();

    assert_eq!(entry.func_id, 1);
    assert_eq!(entry.status, AuditStatus::Fail);
}
