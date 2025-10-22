//! Static Analysis Framework
//!
//! This module provides compile-time analysis tools for optimizing CLARA programs.
//!
//! # Range Analysis
//!
//! The [`range_analysis`] module implements interval analysis to track possible
//! value ranges for integer expressions at compile time.
//!
//! ## Benefits
//!
//! - **Overflow detection**: Identify operations that can never overflow
//! - **Runtime optimization**: Skip runtime checks when safety is proven
//! - **Early error detection**: Find potential overflows at compile time
//!
//! ## Example
//!
//! ```rust
//! use clara_compiler::analyzer::{RangeAnalyzer, ValueRange};
//!
//! let mut analyzer = RangeAnalyzer::new();
//! analyzer.set_range("x", ValueRange::range(0, 100));
//! analyzer.set_range("y", ValueRange::range(0, 50));
//!
//! // Check if x + y can overflow i32
//! let x_range = analyzer.get_range("x");
//! let y_range = analyzer.get_range("y");
//! assert!(!x_range.can_add_overflow_i32(&y_range)); // Proven safe!
//! ```
//!
//! # Future Extensions
//!
//! - Nullability analysis
//! - Escape analysis
//! - Dead code elimination
//! - Constant folding

pub mod range_analysis;

pub use range_analysis::{RangeAnalyzer, ValueRange};
