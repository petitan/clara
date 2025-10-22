//! Audit Log Reader CLI
//!
//! Standalone tool for reading and analyzing CLARA audit logs from binary files.
//!
//! # Usage
//!
//! ```bash
//! # Display audit log as table
//! audit-reader audit.log
//!
//! # Export as JSON
//! audit-reader audit.log --json
//!
//! # Show statistics only
//! audit-reader audit.log --stats-only
//! ```
//!
//! # Binary Format
//!
//! Audit log files contain 12-byte entries:
//! - Bytes 0-3: Type (i32 little-endian) - 2=PRECONDITION, 3=POSTCONDITION
//! - Bytes 4-7: Function ID (i32 little-endian)
//! - Bytes 8-11: Status (i32 little-endian) - 0=OK, 1=FAIL

use anyhow::{Context, Result};
use clara_compiler::audit_reader::{AuditEntry, AuditStatus, AuditType};
use clap::Parser;
use colored::*;
use serde::Serialize;
use std::fs;
use std::path::PathBuf;
use tabled::{Table, Tabled};

/// Audit log reader CLI arguments
#[derive(Parser, Debug)]
#[command(name = "audit-reader")]
#[command(about = "Read and analyze CLARA audit logs", long_about = None)]
struct Args {
    /// Path to binary audit log file
    #[arg(value_name = "FILE")]
    file: PathBuf,

    /// Output as JSON instead of table
    #[arg(long)]
    json: bool,

    /// Show statistics only (no detailed entries)
    #[arg(long)]
    stats_only: bool,
}

/// Table row for display
#[derive(Tabled)]
struct AuditRow {
    #[tabled(rename = "Type")]
    entry_type: String,

    #[tabled(rename = "Function")]
    function: String,

    #[tabled(rename = "Status")]
    status: String,
}

/// JSON-serializable audit entry
#[derive(Serialize)]
struct JsonEntry {
    entry_type: String,
    func_id: i32,
    status: String,
}

/// Statistics summary
#[derive(Debug, Serialize)]
struct Statistics {
    total_entries: usize,
    preconditions: usize,
    postconditions: usize,
    passed: usize,
    failed: usize,
    success_rate: f64,
}

impl Statistics {
    fn new() -> Self {
        Self {
            total_entries: 0,
            preconditions: 0,
            postconditions: 0,
            passed: 0,
            failed: 0,
            success_rate: 0.0,
        }
    }

    fn add_entry(&mut self, entry: &AuditEntry) {
        self.total_entries += 1;

        match entry.entry_type {
            AuditType::Precondition => self.preconditions += 1,
            AuditType::Postcondition => self.postconditions += 1,
        }

        match entry.status {
            AuditStatus::Ok => self.passed += 1,
            AuditStatus::Fail => self.failed += 1,
        }
    }

    fn compute_success_rate(&mut self) {
        if self.total_entries > 0 {
            self.success_rate = (self.passed as f64 / self.total_entries as f64) * 100.0;
        }
    }

    fn display(&self) {
        println!("\n{}", "═".repeat(60));
        println!("{}", "📊 AUDIT LOG STATISTICS".bright_cyan().bold());
        println!("{}", "═".repeat(60));
        println!("Total Entries:    {}", self.total_entries);
        println!("  Preconditions:  {}", self.preconditions);
        println!("  Postconditions: {}", self.postconditions);
        println!();
        println!("Results:");
        println!("  {} Passed: {}", "✓".green(), self.passed);
        println!("  {} Failed: {}", "✗".red(), self.failed);
        println!();
        println!(
            "Success Rate:     {:.1}%",
            self.success_rate
        );
        println!("{}", "═".repeat(60));
    }
}

/// Read and parse all audit entries from binary file
fn read_audit_log(file_path: &PathBuf) -> Result<Vec<AuditEntry>> {
    let data = fs::read(file_path)
        .with_context(|| format!("Failed to read file: {}", file_path.display()))?;

    if data.is_empty() {
        return Ok(Vec::new());
    }

    let mut entries = Vec::new();
    let mut offset = 0;

    while offset + 12 <= data.len() {
        match AuditEntry::from_bytes(&data, offset) {
            Ok(entry) => {
                entries.push(entry);
                offset += 12;
            }
            Err(e) => {
                eprintln!(
                    "{} Warning: Failed to parse entry at offset {}: {}",
                    "⚠️".yellow(),
                    offset,
                    e
                );
                // Skip to next potential entry
                offset += 12;
            }
        }
    }

    if offset < data.len() {
        eprintln!(
            "{} Warning: {} trailing bytes ignored (not enough for full entry)",
            "⚠️".yellow(),
            data.len() - offset
        );
    }

    Ok(entries)
}

/// Display entries as table
fn display_table(entries: &[AuditEntry]) {
    if entries.is_empty() {
        println!("{}", "No audit entries found.".yellow());
        return;
    }

    let rows: Vec<AuditRow> = entries
        .iter()
        .map(|e| AuditRow {
            entry_type: format!("{}", e.entry_type),
            function: format!("func_{}", e.func_id),
            status: format!("{}", e.status),
        })
        .collect();

    let table = Table::new(rows).to_string();
    println!("\n{}", table);
}

/// Output entries as JSON
fn output_json(entries: &[AuditEntry], stats: &Statistics) -> Result<()> {
    let json_entries: Vec<JsonEntry> = entries
        .iter()
        .map(|e| JsonEntry {
            entry_type: format!("{}", e.entry_type),
            func_id: e.func_id,
            status: format!("{}", e.status),
        })
        .collect();

    let output = serde_json::json!({
        "entries": json_entries,
        "statistics": stats,
    });

    println!("{}", serde_json::to_string_pretty(&output)?);
    Ok(())
}

fn main() -> Result<()> {
    let args = Args::parse();

    // Read and parse audit log
    let entries = read_audit_log(&args.file)?;

    // Compute statistics
    let mut stats = Statistics::new();
    for entry in &entries {
        stats.add_entry(entry);
    }
    stats.compute_success_rate();

    // Output based on flags
    if args.json {
        output_json(&entries, &stats)?;
    } else {
        if !args.stats_only {
            display_table(&entries);
        }
        stats.display();
    }

    Ok(())
}
