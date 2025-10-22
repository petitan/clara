//! Compilation Logger
//!
//! This module provides colorized logging and error tracking for the CLARA compiler.
//!
//! # Features
//!
//! - **Phase Tracking**: Track compilation phases with timing information
//! - **Error Collection**: Accumulate errors with location information
//! - **Warning Collection**: Track warnings separately from errors
//! - **Colored Output**: Beautiful terminal output with emoji and colors
//! - **Compilation Summary**: Detailed summary with phase timing and error counts
//!
//! # Example
//!
//! ```rust
//! use clara_compiler::logger::Logger;
//!
//! let mut logger = Logger::new(true); // verbose = true
//!
//! logger.start_phase("PARSING");
//! logger.info("Parsing input file...");
//! logger.success("Parsing complete!");
//! logger.end_phase();
//!
//! logger.start_phase("TYPE CHECKING");
//! logger.error("Type mismatch", Some("module.function:42".to_string()));
//! logger.warn("Unused variable", Some("module.function:10".to_string()));
//! logger.end_phase();
//!
//! logger.summary(); // Print compilation summary
//!
//! if logger.has_errors() {
//!     println!("Compilation failed!");
//! }
//! ```

use colored::*;
use std::time::Instant;

/// Compilation logger with error tracking and phase timing
///
/// The logger tracks compilation phases, errors, and warnings, providing
/// colorized terminal output and detailed compilation summaries.
///
/// # Audit Trail Support (R7)
///
/// When audit mode is enabled (`--audit` flag), the logger displays the SHA256 hash
/// of the compiled module in the summary. This hash cryptographically verifies the
/// integrity of the code and contracts, enabling audit trail tracking per R7 requirements.
pub struct Logger {
    verbose: bool,
    errors: Vec<CompileError>,
    warnings: Vec<CompileWarning>,
    phases: Vec<Phase>,
    audit_hash: Option<String>,
}

#[derive(Debug, Clone)]
pub struct CompileError {
    pub message: String,
    pub location: Option<String>,
}

#[derive(Debug, Clone)]
pub struct CompileWarning {
    pub message: String,
    pub location: Option<String>,
}

struct Phase {
    name: String,
    start_time: Instant,
    end_time: Option<Instant>,
}

impl Logger {
    pub fn new(verbose: bool) -> Self {
        Self {
            verbose,
            errors: Vec::new(),
            warnings: Vec::new(),
            phases: Vec::new(),
            audit_hash: None,
        }
    }

    /// Set the audit hash for R7 Audit Trail compliance
    ///
    /// # Arguments
    ///
    /// * `hash` - SHA256 hash (64 hex characters) computed from module functions and contracts
    ///
    /// # Example
    ///
    /// ```rust,ignore
    /// let mut logger = Logger::new(true);
    /// let hash = audit::compute_module_hash(&functions);
    /// logger.set_audit_hash(hash);
    /// logger.summary(); // Will display audit hash in summary
    /// ```
    pub fn set_audit_hash(&mut self, hash: String) {
        self.audit_hash = Some(hash);
    }

    pub fn start_phase(&mut self, name: &str) {
        if self.verbose {
            println!("\n{}", "=".repeat(60));
            println!("{} {}", "🚀 PHASE:".bright_blue().bold(), name.bright_white().bold());
            println!("{}", "=".repeat(60));
        }

        self.phases.push(Phase {
            name: name.to_string(),
            start_time: Instant::now(),
            end_time: None,
        });
    }

    pub fn end_phase(&mut self) {
        if let Some(phase) = self.phases.last_mut() {
            let end_time = Instant::now();
            phase.end_time = Some(end_time);

            if self.verbose {
                let duration = end_time - phase.start_time;
                println!("{} Completed in {:?}\n", "✅".green(), duration);
            }
        }
    }

    pub fn info(&self, message: &str) {
        if self.verbose {
            println!("{} {}", "ℹ️ ".cyan(), message);
        }
    }

    pub fn success(&self, message: &str) {
        if self.verbose {
            println!("{} {}", "✅".green(), message);
        }
    }

    pub fn warn(&mut self, message: &str, location: Option<String>) {
        self.warnings.push(CompileWarning {
            message: message.to_string(),
            location: location.clone(),
        });

        if self.verbose {
            print!("{} WARNING: {}", "⚠️ ".yellow(), message.yellow());
            if let Some(loc) = location {
                println!(" (at {})", loc);
            } else {
                println!();
            }
        }
    }

    pub fn error(&mut self, message: &str, location: Option<String>) {
        self.errors.push(CompileError {
            message: message.to_string(),
            location: location.clone(),
        });

        print!("{} ERROR: {}", "❌".red(), message.red().bold());
        if let Some(loc) = location {
            println!(" (at {})", loc);
        } else {
            println!();
        }
    }

    pub fn has_errors(&self) -> bool {
        !self.errors.is_empty()
    }

    pub fn summary(&self) {
        println!("\n{}", "=".repeat(60));
        println!("{}", "📊 COMPILATION SUMMARY".bright_white().bold());
        println!("{}", "=".repeat(60));

        // Phases
        println!("\n{}:", "Phases".bright_white());
        for phase in &self.phases {
            if let Some(end_time) = phase.end_time {
                let duration = end_time - phase.start_time;
                println!("  • {}: {:?}", phase.name, duration);
            }
        }

        // Warnings
        if !self.warnings.is_empty() {
            println!("\n{} Warnings: {}", "⚠️ ".yellow(), self.warnings.len());
            for warning in &self.warnings {
                println!("    - {}", warning.message);
            }
        }

        // Errors
        if !self.errors.is_empty() {
            println!("\n{} Errors: {}", "❌".red(), self.errors.len());
            for error in &self.errors {
                println!("    - {}", error.message);
                if let Some(ref loc) = error.location {
                    println!("      at {}", loc);
                }
            }
        }

        // Audit Trail (R7)
        if let Some(ref hash) = self.audit_hash {
            println!("\n{}", "🔐 AUDIT TRAIL (R7)".bright_cyan().bold());
            println!("  Module SHA256: {}", hash.bright_yellow());
            println!("  ✓ Cryptographic integrity enabled");
        }

        // Final status
        if !self.errors.is_empty() {
            println!("\n{}", "❌ Compilation FAILED".red().bold());
        } else {
            println!("\n{}", "✅ Compilation SUCCESSFUL".green().bold());
        }

        println!("{}", "=".repeat(60));
    }
}
