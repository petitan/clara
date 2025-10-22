//! # CLARA Compiler Library
//!
//! The CLARA (Clean Language for Reliable Applications) compiler is a production-ready
//! compiler that translates CLARA programs to WebAssembly (WASM) with comprehensive
//! Design by Contract support and formal verification.
//!
//! ## Architecture
//!
//! The compiler pipeline consists of the following phases:
//!
//! ```text
//! ┌─────────┐    ┌──────────────┐    ┌──────────┐    ┌──────────────┐
//! │  Parser │ -> │ Type Checker │ -> │ Analyzer │ -> │   Verifier   │
//! └─────────┘    └──────────────┘    └──────────┘    └──────────────┘
//!                                                             │
//!                                                             ▼
//!                                                    ┌─────────────────┐
//!                                                    │  Code Generator │
//!                                                    └─────────────────┘
//!                                                             │
//!                                                             ▼
//!                                                       WASM Output
//! ```
//!
//! ## Modules
//!
//! - [`parser`]: JSON to AST parsing
//! - [`ast`]: Abstract Syntax Tree definitions
//! - [`typechecker`]: Static type checking and inference
//! - [`analyzer`]: Range analysis and overflow detection
//! - [`verifier`]: Formal verification (R1-R7 rules)
//! - [`codegen`]: WASM code generation
//! - [`logger`]: Compilation phase tracking
//! - [`audit`]: Audit trail generation (R7)
//!
//! ## Usage Example
//!
//! ```no_run
//! use clara_compiler::{compile_module, CompileOptions};
//!
//! let options = CompileOptions {
//!     input: "program.clara".to_string(),
//!     output: "program".to_string(),
//!     verify: true,
//!     contracts: "all".to_string(),
//!     verbose: true,
//!     audit_trail: false,
//! };
//!
//! let result = compile_module(&options).unwrap();
//! assert!(result.success);
//! ```
//!
//! ## Features
//!
//! - **Design by Contract**: Runtime precondition and postcondition validation
//! - **Formal Verification**: Seven verification rules (R1-R7) ensure program correctness
//! - **Security**: Integer overflow detection, float safety, array bounds checking
//! - **WASM Target**: Portable, near-native performance
//! - **Contract Modes**: Off/Entry/All for flexible overhead control

pub mod analyzer;
pub mod ast;
pub mod audit;
pub mod audit_reader;
pub mod codegen;
pub mod logger;
pub mod parser;
pub mod typechecker;
pub mod verifier;

use anyhow::Result;
use logger::Logger;
use std::fs;
use std::path::Path;
use std::process::Command;
use std::str::FromStr;

/// Compilation options for the public API.
///
/// This struct configures all aspects of the compilation process, including
/// input/output paths, verification settings, and contract checking modes.
///
/// # Fields
///
/// * `input` - Path to the input CLARA source file (`.clara` extension)
/// * `output` - Base path for output files (`.wat` and `.wasm` will be appended)
/// * `verify` - Enable formal verification (R1-R7 rules)
/// * `contracts` - Contract checking mode: `"off"`, `"entry"`, or `"all"`
/// * `verbose` - Enable detailed compilation phase logging
/// * `audit_trail` - Enable audit trail generation with SHA256 hashing (R7)
///
/// # Examples
///
/// ```
/// use clara_compiler::CompileOptions;
///
/// let options = CompileOptions {
///     input: "my_program.clara".to_string(),
///     output: "output".to_string(),
///     verify: true,
///     contracts: "all".to_string(),
///     verbose: true,
///     audit_trail: false,
/// };
/// ```
#[derive(Debug, Clone)]
pub struct CompileOptions {
    pub input: String,
    pub output: String,
    pub verify: bool,
    pub contracts: String,
    pub verbose: bool,
    pub audit_trail: bool,
}

/// Result of a compilation operation.
///
/// Contains the success status and optional audit trail hash for verification.
///
/// # Fields
///
/// * `success` - `true` if compilation succeeded without errors
/// * `audit_hash` - SHA256 hash of the module (only if `audit_trail` was enabled)
///
/// # Examples
///
/// ```no_run
/// use clara_compiler::{compile_module, CompileOptions};
///
/// let options = CompileOptions {
///     input: "program.clara".to_string(),
///     output: "program".to_string(),
///     verify: false,
///     contracts: "all".to_string(),
///     verbose: false,
///     audit_trail: true,
/// };
///
/// let result = compile_module(&options).unwrap();
/// if result.success {
///     println!("Compilation succeeded!");
///     if let Some(hash) = result.audit_hash {
///         println!("Audit hash: {}", hash);
///     }
/// }
/// ```
#[derive(Debug, Clone)]
pub struct CompileResult {
    pub success: bool,
    pub audit_hash: Option<String>,
}

/// Contract checking mode
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ContractMode {
    /// No contract checking (0% overhead)
    Off,
    /// Only check preconditions at entry points (5-10% overhead)
    Entry,
    /// Check all contracts - preconditions and postconditions (20-35% overhead)
    All,
}

impl FromStr for ContractMode {
    type Err = String;

    fn from_str(s: &str) -> Result<Self, Self::Err> {
        match s.to_lowercase().as_str() {
            "off" => Ok(ContractMode::Off),
            "entry" => Ok(ContractMode::Entry),
            "all" => Ok(ContractMode::All),
            _ => Err(format!("Invalid contract mode: '{}'. Valid options: off, entry, all", s)),
        }
    }
}

impl std::fmt::Display for ContractMode {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            ContractMode::Off => write!(f, "off"),
            ContractMode::Entry => write!(f, "entry"),
            ContractMode::All => write!(f, "all"),
        }
    }
}

pub struct Compiler {
    verbose: bool,
    contract_mode: ContractMode,
    enable_verification: bool,
    enable_audit: bool,
    audit_hash: Option<String>,
}

impl Compiler {
    pub fn new(verbose: bool, contract_mode: ContractMode, enable_verification: bool, enable_audit: bool) -> Self {
        Self {
            verbose,
            contract_mode,
            enable_verification,
            enable_audit,
            audit_hash: None,
        }
    }

    pub fn compile(&mut self, input_file: &Path, output_file: Option<&Path>) -> Result<bool> {
        let mut logger = Logger::new(self.verbose);

        println!("╔═══════════════════════════════════════════════════════════╗");
        println!("║          CLARA → WASM Compiler v0.1.0 (Rust)            ║");
        println!("╚═══════════════════════════════════════════════════════════╝\n");

        logger.info(&format!("Input: {}", input_file.display()));

        // Read source file
        let source = fs::read_to_string(input_file)?;

        // Parse
        let mut parser = parser::Parser::new(&mut logger);
        let module = match parser.parse(&source, &input_file.display().to_string()) {
            Ok(m) => m,
            Err(e) => {
                logger.error(&format!("Parse error: {}", e), None);
                logger.summary();
                return Ok(false);
            }
        };

        // Type check
        let mut type_checker = typechecker::TypeChecker::new(&mut logger);
        let typed_module = match type_checker.check(&module) {
            Ok(m) => m,
            Err(_) => {
                logger.summary();
                return Ok(false);
            }
        };

        // Compute audit hash (if enabled)
        if self.enable_audit {
            let hash = audit::compute_module_hash(&typed_module.functions);
            self.audit_hash = Some(hash);
        }

        // Formal verification (if enabled)
        if self.enable_verification {
            let mut verifier = verifier::Verifier::new(&mut logger);
            match verifier.verify(&typed_module) {
                Ok(result) => {
                    // Print all violations (errors and warnings)
                    for violation in &result.violations {
                        let msg = format!(
                            "[{}] {}: {}",
                            violation.rule_id,
                            violation.function,
                            violation.reason
                        );
                        match violation.severity {
                            verifier::Severity::Error | verifier::Severity::Critical => {
                                logger.error(&msg, None);
                            }
                            verifier::Severity::Warning => {
                                logger.warn(&msg, None);
                            }
                        }
                    }

                    // Only fail compilation if there are errors
                    if !result.is_verified() {
                        logger.summary();
                        return Ok(false);
                    }
                }
                Err(e) => {
                    logger.error(&format!("Verification error: {}", e), None);
                    logger.summary();
                    return Ok(false);
                }
            }
        }

        // Generate code
        let mut code_gen = codegen::CodeGenerator::new(&mut logger, self.contract_mode, self.enable_audit);

        // Set audit hash for WASM custom section (R7)
        if let Some(hash) = &self.audit_hash {
            code_gen.set_audit_hash(hash.clone());
        }

        let wat = code_gen.generate(&typed_module)?;

        // Determine output file names
        let base_name = output_file.unwrap_or_else(|| {
            Path::new(input_file.file_stem().unwrap_or_default())
        });

        let wat_file = base_name.with_extension("wat");
        let wasm_file = base_name.with_extension("wasm");

        // Write WAT file
        fs::write(&wat_file, wat)?;
        logger.success(&format!("Written: {}", wat_file.display()));

        // Compile WAT → WASM using wat2wasm
        let mut cmd = Command::new("wat2wasm");
        cmd.arg(&wat_file).arg("-o").arg(&wasm_file);

        // Enable annotations for custom sections (R7 audit trail)
        if self.enable_audit {
            cmd.arg("--enable-annotations");
        }

        match cmd.status() {
            Ok(status) if status.success() => {
                logger.success(&format!("Written: {}", wasm_file.display()));
            }
            Ok(_) => {
                logger.warn("wat2wasm failed, only WAT file generated", None);
            }
            Err(_) => {
                logger.warn("wat2wasm not available, only WAT file generated", None);
            }
        }

        // Set audit hash in logger if audit trail is enabled (R7)
        if let Some(ref hash) = self.audit_hash {
            logger.set_audit_hash(hash.clone());
        }

        // Summary
        logger.summary();

        Ok(!logger.has_errors())
    }

    /// Get audit hash if audit trail is enabled
    pub fn get_audit_hash(&self) -> Option<String> {
        self.audit_hash.clone()
    }
}

/// Public API: Compile a CLARA module with options
pub fn compile_module(options: &CompileOptions) -> Result<CompileResult> {
    let contract_mode = ContractMode::from_str(&options.contracts)
        .map_err(|e| anyhow::anyhow!(e))?;

    let mut compiler = Compiler::new(
        options.verbose,
        contract_mode,
        options.verify,
        options.audit_trail,
    );

    let input_path = Path::new(&options.input);
    let output_path = Path::new(&options.output);

    let success = compiler.compile(input_path, Some(output_path))?;
    let audit_hash = compiler.get_audit_hash();

    Ok(CompileResult {
        success,
        audit_hash,
    })
}
