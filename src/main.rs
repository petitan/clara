//! CLARA Command-Line Interface
//!
//! The main entry point for the CLARA compiler. Provides a command-line interface
//! for compiling CLARA source files to WebAssembly.
//!
//! # Usage
//!
//! ```bash
//! clara input.clara -o output
//! clara input.clara --contracts off --verbose false
//! clara input.clara --verify --audit
//! ```
//!
//! # Compilation Pipeline
//!
//! 1. **Parsing**: JSON AST → Internal AST
//! 2. **Type Checking**: Static type validation
//! 3. **Formal Verification**: R1-R7 rule checking (optional)
//! 4. **Code Generation**: Internal AST → WebAssembly Text (WAT)
//! 5. **Assembly**: WAT → WASM binary
//!
//! # Exit Codes
//!
//! - `0` - Compilation successful
//! - `1` - Compilation failed (type errors, verification errors, or fatal errors)

use clara_compiler::{Compiler, ContractMode};
use clap::Parser;
use std::path::PathBuf;
use std::process;

/// Command-line arguments for the CLARA compiler
#[derive(Parser)]
#[command(name = "clara")]
#[command(author = "CLARA Team")]
#[command(version = "0.1.0")]
#[command(about = "CLARA → WASM Compiler", long_about = None)]
struct Cli {
    /// Input CLARA file
    input: PathBuf,

    /// Output file (without extension)
    #[arg(short, long)]
    output: Option<PathBuf>,

    /// Verbose output
    #[arg(short, long, default_value_t = true)]
    verbose: bool,

    /// Contract checking mode: off, entry, all
    #[arg(short, long, default_value = "all")]
    contracts: ContractMode,

    /// Enable formal verification (R1-R7)
    #[arg(long, default_value_t = true)]
    verify: bool,

    /// Enable audit trail logging (R7)
    #[arg(long, default_value_t = false)]
    audit: bool,
}

/// Main entry point for the CLARA compiler
///
/// Parses command-line arguments, initializes the compiler with the specified
/// configuration, and executes the compilation pipeline.
///
/// # Process
///
/// 1. Parse CLI arguments using clap
/// 2. Initialize compiler with verbose, contract mode, verification, and audit flags
/// 3. Execute compilation
/// 4. Exit with appropriate status code
///
/// # Exit Codes
///
/// - `0` - Compilation completed successfully without errors
/// - `1` - Compilation failed due to errors or fatal error occurred
fn main() {
    let cli = Cli::parse();

    let mut compiler = Compiler::new(cli.verbose, cli.contracts, cli.verify, cli.audit);

    match compiler.compile(&cli.input, cli.output.as_deref()) {
        Ok(success) => {
            if success {
                process::exit(0);
            } else {
                process::exit(1);
            }
        }
        Err(e) => {
            eprintln!("Fatal error: {}", e);
            process::exit(1);
        }
    }
}
