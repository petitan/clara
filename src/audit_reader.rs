//! Audit Log Reader Module
//!
//! Provides functionality to parse and analyze audit log entries from WASM memory.
//!
//! # Memory Layout
//!
//! Audit entries are stored in linear memory starting at `AUDIT_BASE` (50000).
//! Each entry is 12 bytes:
//!
//! ```text
//! [type: i32][func_id: i32][status: i32]
//!  ^          ^              ^
//!  |          |              +--- 0=OK, 1=FAIL
//!  |          +------------------ Function ID (0, 1, 2, ...)
//!  +----------------------------- 2=PRECONDITION, 3=POSTCONDITION
//! ```
//!
//! # Example
//!
//! ```rust,ignore
//! use clara_compiler::audit_reader::AuditEntry;
//!
//! let memory_data: Vec<u8> = vec![
//!     2, 0, 0, 0,  // PRECONDITION
//!     0, 0, 0, 0,  // func_id = 0
//!     0, 0, 0, 0,  // OK
//! ];
//!
//! let entry = AuditEntry::from_bytes(&memory_data, 0).unwrap();
//! println!("{}", entry);  // "PRECONDITION func_0 OK"
//! ```

use std::fmt;

/// Audit entry type (precondition or postcondition)
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum AuditType {
    /// Precondition check (requires)
    Precondition = 2,
    /// Postcondition check (ensures)
    Postcondition = 3,
}

impl fmt::Display for AuditType {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            AuditType::Precondition => write!(f, "PRECONDITION"),
            AuditType::Postcondition => write!(f, "POSTCONDITION"),
        }
    }
}

impl TryFrom<i32> for AuditType {
    type Error = String;

    fn try_from(value: i32) -> Result<Self, Self::Error> {
        match value {
            2 => Ok(AuditType::Precondition),
            3 => Ok(AuditType::Postcondition),
            _ => Err(format!("Invalid audit type: {}", value)),
        }
    }
}

/// Audit entry status (OK or FAIL)
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum AuditStatus {
    /// Contract check passed
    Ok = 0,
    /// Contract check failed
    Fail = 1,
}

impl fmt::Display for AuditStatus {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            AuditStatus::Ok => write!(f, "OK"),
            AuditStatus::Fail => write!(f, "FAIL"),
        }
    }
}

impl TryFrom<i32> for AuditStatus {
    type Error = String;

    fn try_from(value: i32) -> Result<Self, Self::Error> {
        match value {
            0 => Ok(AuditStatus::Ok),
            1 => Ok(AuditStatus::Fail),
            _ => Err(format!("Invalid audit status: {}", value)),
        }
    }
}

/// Single audit log entry
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct AuditEntry {
    /// Type of check (precondition or postcondition)
    pub entry_type: AuditType,
    /// Function ID (0-based index)
    pub func_id: i32,
    /// Status (OK or FAIL)
    pub status: AuditStatus,
}

impl AuditEntry {
    /// Parse an audit entry from bytes at a given offset
    ///
    /// # Arguments
    ///
    /// * `data` - Raw memory bytes containing audit log
    /// * `offset` - Byte offset where the entry starts (should be multiple of 12)
    ///
    /// # Returns
    ///
    /// Parsed `AuditEntry` or error message
    ///
    /// # Example
    ///
    /// ```rust,ignore
    /// let data = vec![2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
    /// let entry = AuditEntry::from_bytes(&data, 0)?;
    /// assert_eq!(entry.entry_type, AuditType::Precondition);
    /// ```
    pub fn from_bytes(data: &[u8], offset: usize) -> Result<Self, String> {
        if offset + 12 > data.len() {
            return Err(format!(
                "Not enough data: need 12 bytes at offset {}, but only {} bytes available",
                offset,
                data.len() - offset
            ));
        }

        // Parse type (i32 little-endian)
        let type_bytes = [
            data[offset],
            data[offset + 1],
            data[offset + 2],
            data[offset + 3],
        ];
        let type_val = i32::from_le_bytes(type_bytes);
        let entry_type = AuditType::try_from(type_val)?;

        // Parse func_id (i32 little-endian)
        let func_id_bytes = [
            data[offset + 4],
            data[offset + 5],
            data[offset + 6],
            data[offset + 7],
        ];
        let func_id = i32::from_le_bytes(func_id_bytes);

        // Parse status (i32 little-endian)
        let status_bytes = [
            data[offset + 8],
            data[offset + 9],
            data[offset + 10],
            data[offset + 11],
        ];
        let status_val = i32::from_le_bytes(status_bytes);
        let status = AuditStatus::try_from(status_val)?;

        Ok(AuditEntry {
            entry_type,
            func_id,
            status,
        })
    }
}

impl fmt::Display for AuditEntry {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(
            f,
            "{} func_{} {}",
            self.entry_type, self.func_id, self.status
        )
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_audit_type_conversion() {
        assert_eq!(AuditType::try_from(2).unwrap(), AuditType::Precondition);
        assert_eq!(AuditType::try_from(3).unwrap(), AuditType::Postcondition);
        assert!(AuditType::try_from(4).is_err());
    }

    #[test]
    fn test_audit_status_conversion() {
        assert_eq!(AuditStatus::try_from(0).unwrap(), AuditStatus::Ok);
        assert_eq!(AuditStatus::try_from(1).unwrap(), AuditStatus::Fail);
        assert!(AuditStatus::try_from(2).is_err());
    }

    #[test]
    fn test_audit_entry_display() {
        let entry = AuditEntry {
            entry_type: AuditType::Precondition,
            func_id: 0,
            status: AuditStatus::Ok,
        };

        assert_eq!(format!("{}", entry), "PRECONDITION func_0 OK");
    }
}
