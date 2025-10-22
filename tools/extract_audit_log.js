#!/usr/bin/env node

/**
 * Extract Audit Log from WASM Binary
 *
 * This Node.js script runs a CLARA-compiled WASM module and extracts
 * the audit log from memory after execution.
 *
 * Usage:
 *   node extract_audit_log.js <wasm_file> [output_file]
 *
 * Example:
 *   node extract_audit_log.js program.wasm audit.log
 *
 * The script will:
 * 1. Load and instantiate the WASM module
 * 2. Call the main function with provided arguments
 * 3. Read audit log from memory offset 50000 (AUDIT_BASE)
 * 4. Save raw binary audit data to output file
 * 5. Display summary of extracted entries
 */

const fs = require('fs');
const path = require('path');

// Constants (must match codegen AUDIT_BASE)
const AUDIT_BASE = 50000;
const ENTRY_SIZE = 12;  // 3 x i32 (type, func_id, status)
const MAX_ENTRIES = 100;  // Safety limit

// Parse command line arguments
if (process.argv.length < 3) {
    console.error('Usage: node extract_audit_log.js <wasm_file> [output_file]');
    console.error('');
    console.error('Example:');
    console.error('  node extract_audit_log.js program.wasm audit.log');
    process.exit(1);
}

const wasmFile = process.argv[2];
const outputFile = process.argv[3] || wasmFile.replace(/\.wasm$/, '.audit.log');

// Check if WASM file exists
if (!fs.existsSync(wasmFile)) {
    console.error(`Error: File not found: ${wasmFile}`);
    process.exit(1);
}

// Read WASM binary
const wasmBuffer = fs.readFileSync(wasmFile);

// Runtime imports (minimal environment)
const imports = {
    env: {
        // Memory will be created by the WASM module itself
        // Add any required imports here (e.g., print functions)
    }
};

// Load and instantiate WASM
WebAssembly.instantiate(wasmBuffer, imports)
    .then(result => {
        const { instance } = result;
        const { exports } = instance;

        console.log('✓ WASM module loaded successfully');
        console.log(`  Exports: ${Object.keys(exports).join(', ')}`);

        // Get memory
        const memory = exports.memory;
        if (!memory) {
            throw new Error('WASM module does not export memory');
        }

        console.log(`  Memory: ${memory.buffer.byteLength} bytes`);

        // Find and call main function (try different common names)
        const mainFuncs = ['main', '_start', 'run', 'test_func'];
        let mainFunc = null;

        for (const funcName of mainFuncs) {
            if (typeof exports[funcName] === 'function') {
                mainFunc = exports[funcName];
                console.log(`\n⚙️  Calling function: ${funcName}()`);

                try {
                    // Call with default arguments (adjust as needed)
                    const result = mainFunc(10);  // Example: pass 10 as argument
                    console.log(`  Result: ${result}`);
                } catch (e) {
                    console.warn(`  Warning: Function threw error: ${e.message}`);
                    // Continue anyway to extract audit log
                }
                break;
            }
        }

        if (!mainFunc) {
            console.warn('\n⚠️  No main function found, extracting audit log anyway');
        }

        // Extract audit log from memory
        console.log(`\n📊 Extracting audit log from memory offset ${AUDIT_BASE}...`);

        const memoryView = new Uint8Array(memory.buffer);
        const auditData = [];
        let entryCount = 0;

        // Scan for audit entries
        for (let i = 0; i < MAX_ENTRIES; i++) {
            const offset = AUDIT_BASE + (i * ENTRY_SIZE);

            if (offset + ENTRY_SIZE > memoryView.length) {
                break;
            }

            // Read entry (3 x i32 little-endian)
            const type = new Int32Array(memory.buffer, offset, 1)[0];
            const funcId = new Int32Array(memory.buffer, offset + 4, 1)[0];
            const status = new Int32Array(memory.buffer, offset + 8, 1)[0];

            // Check if this is a valid entry (type must be 2 or 3)
            if (type === 2 || type === 3) {
                // Copy raw bytes
                for (let j = 0; j < ENTRY_SIZE; j++) {
                    auditData.push(memoryView[offset + j]);
                }
                entryCount++;

                const typeStr = type === 2 ? 'PRECONDITION' : 'POSTCONDITION';
                const statusStr = status === 0 ? 'OK' : 'FAIL';
                console.log(`  Entry ${entryCount}: ${typeStr} func_${funcId} ${statusStr}`);
            } else if (type === 0 && funcId === 0 && status === 0) {
                // Uninitialized memory - stop scanning
                break;
            } else {
                // Invalid entry - might be end of log
                break;
            }
        }

        if (entryCount === 0) {
            console.log('  (No audit entries found - memory might be uninitialized)');
            console.log('  Hint: Make sure contracts are enabled (--contracts all)');
        }

        // Write binary data to file
        const buffer = Buffer.from(auditData);
        fs.writeFileSync(outputFile, buffer);

        console.log(`\n✓ Audit log saved to: ${outputFile}`);
        console.log(`  Total entries: ${entryCount}`);
        console.log(`  File size: ${buffer.length} bytes`);

        if (entryCount > 0) {
            console.log(`\n💡 To view formatted audit log, run:`);
            console.log(`  ./target/release/audit-reader ${outputFile}`);
        }

        process.exit(0);
    })
    .catch(err => {
        console.error('Error:', err.message);
        process.exit(1);
    });
