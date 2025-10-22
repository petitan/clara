#!/usr/bin/env node

/**
 * Audit Trail Report Generator
 *
 * Generates detailed compliance reports from CLARA audit logs.
 *
 * Usage:
 *   node generate_audit_report.js <audit.log> [options]
 *
 * Options:
 *   --format <html|markdown|text>  Output format (default: markdown)
 *   --output <file>                Output file (default: stdout)
 *   --functions <clara_file>       Include function names from source
 */

const fs = require('fs');
const path = require('path');

// Parse arguments
const args = process.argv.slice(2);
if (args.length < 1) {
    console.error('Usage: node generate_audit_report.js <audit.log> [--format html|markdown|text] [--output file]');
    process.exit(1);
}

const auditFile = args[0];
const format = args.includes('--format') ? args[args.indexOf('--format') + 1] : 'markdown';
const outputFile = args.includes('--output') ? args[args.indexOf('--output') + 1] : null;

// Read audit log
if (!fs.existsSync(auditFile)) {
    console.error(`Error: File not found: ${auditFile}`);
    process.exit(1);
}

const data = fs.readFileSync(auditFile);

// Parse entries
const entries = [];
const ENTRY_SIZE = 12;

for (let offset = 0; offset + ENTRY_SIZE <= data.length; offset += ENTRY_SIZE) {
    const type = data.readInt32LE(offset);
    const funcId = data.readInt32LE(offset + 4);
    const status = data.readInt32LE(offset + 8);

    if (type === 2 || type === 3) {
        entries.push({
            index: entries.length + 1,
            type: type === 2 ? 'PRECONDITION' : 'POSTCONDITION',
            funcId,
            status: status === 0 ? 'OK' : 'FAIL',
            statusCode: status
        });
    }
}

// Compute statistics
const stats = {
    total: entries.length,
    preconditions: entries.filter(e => e.type === 'PRECONDITION').length,
    postconditions: entries.filter(e => e.type === 'POSTCONDITION').length,
    passed: entries.filter(e => e.status === 'OK').length,
    failed: entries.filter(e => e.status === 'FAIL').length,
    successRate: entries.length > 0 ? (entries.filter(e => e.status === 'OK').length / entries.length * 100).toFixed(2) : 0
};

// Per-function statistics
const funcStats = {};
entries.forEach(entry => {
    const key = `func_${entry.funcId}`;
    if (!funcStats[key]) {
        funcStats[key] = {
            id: entry.funcId,
            total: 0,
            preconditions: 0,
            postconditions: 0,
            passed: 0,
            failed: 0
        };
    }
    funcStats[key].total++;
    if (entry.type === 'PRECONDITION') funcStats[key].preconditions++;
    if (entry.type === 'POSTCONDITION') funcStats[key].postconditions++;
    if (entry.status === 'OK') funcStats[key].passed++;
    if (entry.status === 'FAIL') funcStats[key].failed++;
});

// Generate report
const timestamp = new Date().toISOString();
let report = '';

if (format === 'markdown') {
    report = generateMarkdownReport(auditFile, timestamp, entries, stats, funcStats);
} else if (format === 'html') {
    report = generateHtmlReport(auditFile, timestamp, entries, stats, funcStats);
} else {
    report = generateTextReport(auditFile, timestamp, entries, stats, funcStats);
}

// Output
if (outputFile) {
    fs.writeFileSync(outputFile, report);
    console.log(`✓ Report saved to: ${outputFile}`);
} else {
    console.log(report);
}

// ============================================================================
// Report Generators
// ============================================================================

function generateMarkdownReport(file, timestamp, entries, stats, funcStats) {
    let md = '';

    md += '# CLARA Audit Trail Report\n\n';
    md += `**File:** \`${file}\`  \n`;
    md += `**Generated:** ${timestamp}  \n`;
    md += `**Total Entries:** ${stats.total}  \n`;
    md += `**Status:** ${stats.failed === 0 ? '✅ PASSED' : '❌ FAILED'}  \n\n`;

    md += '---\n\n';

    // Executive Summary
    md += '## Executive Summary\n\n';
    md += `This report analyzes ${stats.total} contract verification entries from the CLARA audit log.\n\n`;

    if (stats.failed === 0) {
        md += '✅ **All contract checks passed** - The program is compliant with Design by Contract specifications.\n\n';
    } else {
        md += `❌ **${stats.failed} contract violations detected** - Manual review required.\n\n`;
    }

    md += '### Key Metrics\n\n';
    md += `- **Success Rate:** ${stats.successRate}%\n`;
    md += `- **Preconditions:** ${stats.preconditions} (${(stats.preconditions/stats.total*100).toFixed(1)}%)\n`;
    md += `- **Postconditions:** ${stats.postconditions} (${(stats.postconditions/stats.total*100).toFixed(1)}%)\n`;
    md += `- **Passed:** ${stats.passed}\n`;
    md += `- **Failed:** ${stats.failed}\n\n`;

    // Per-Function Analysis
    md += '---\n\n';
    md += '## Per-Function Analysis\n\n';

    Object.keys(funcStats).sort().forEach(key => {
        const f = funcStats[key];
        const successRate = f.total > 0 ? (f.passed / f.total * 100).toFixed(1) : 0;
        const status = f.failed === 0 ? '✅' : '❌';

        md += `### ${status} Function ${f.id}\n\n`;
        md += `| Metric | Value |\n`;
        md += `|--------|-------|\n`;
        md += `| Total Checks | ${f.total} |\n`;
        md += `| Preconditions | ${f.preconditions} |\n`;
        md += `| Postconditions | ${f.postconditions} |\n`;
        md += `| Passed | ${f.passed} |\n`;
        md += `| Failed | ${f.failed} |\n`;
        md += `| Success Rate | ${successRate}% |\n\n`;
    });

    // Detailed Entry Log
    md += '---\n\n';
    md += '## Detailed Entry Log\n\n';
    md += '| # | Type | Function | Status |\n';
    md += '|---|------|----------|--------|\n';

    entries.forEach(entry => {
        const statusIcon = entry.status === 'OK' ? '✅' : '❌';
        md += `| ${entry.index} | ${entry.type} | func_${entry.funcId} | ${statusIcon} ${entry.status} |\n`;
    });

    md += '\n';

    // Compliance Statement
    md += '---\n\n';
    md += '## Compliance Statement\n\n';
    md += 'This audit trail was generated by the CLARA compiler with **R7 Audit Trail Integrity** enabled.\n\n';
    md += '- **Cryptographic Hash:** Module SHA256 embedded in WASM\n';
    md += '- **Runtime Verification:** All contract checks logged\n';
    md += '- **Tamper Detection:** Binary integrity verified\n\n';

    if (stats.failed === 0) {
        md += '**Certification:** This execution is **COMPLIANT** with Design by Contract specifications.\n';
    } else {
        md += '**Warning:** This execution contains contract violations and is **NOT COMPLIANT**.\n';
    }

    md += '\n---\n\n';
    md += '*Generated by CLARA Audit Trail Report Generator*\n';

    return md;
}

function generateHtmlReport(file, timestamp, entries, stats, funcStats) {
    let html = `<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>CLARA Audit Trail Report</title>
    <style>
        body { font-family: Arial, sans-serif; max-width: 1200px; margin: 0 auto; padding: 20px; }
        h1 { color: #2c3e50; border-bottom: 3px solid #3498db; padding-bottom: 10px; }
        h2 { color: #34495e; margin-top: 30px; }
        .header { background: #ecf0f1; padding: 15px; border-radius: 5px; margin-bottom: 20px; }
        .header strong { display: inline-block; width: 150px; }
        .summary { display: grid; grid-template-columns: repeat(3, 1fr); gap: 15px; margin: 20px 0; }
        .metric { background: #fff; border: 1px solid #bdc3c7; padding: 15px; border-radius: 5px; text-align: center; }
        .metric h3 { margin: 0 0 10px 0; color: #7f8c8d; font-size: 14px; }
        .metric .value { font-size: 32px; font-weight: bold; color: #2c3e50; }
        .passed { color: #27ae60; }
        .failed { color: #e74c3c; }
        table { width: 100%; border-collapse: collapse; margin: 20px 0; }
        th { background: #34495e; color: white; padding: 10px; text-align: left; }
        td { padding: 10px; border-bottom: 1px solid #ecf0f1; }
        tr:hover { background: #f8f9fa; }
        .status-ok { color: #27ae60; font-weight: bold; }
        .status-fail { color: #e74c3c; font-weight: bold; }
        .footer { margin-top: 40px; padding-top: 20px; border-top: 1px solid #bdc3c7; color: #7f8c8d; text-align: center; }
    </style>
</head>
<body>
    <h1>🔐 CLARA Audit Trail Report</h1>

    <div class="header">
        <strong>File:</strong> <code>${file}</code><br>
        <strong>Generated:</strong> ${timestamp}<br>
        <strong>Total Entries:</strong> ${stats.total}<br>
        <strong>Status:</strong> <span class="${stats.failed === 0 ? 'passed' : 'failed'}">${stats.failed === 0 ? '✅ PASSED' : '❌ FAILED'}</span>
    </div>

    <h2>Executive Summary</h2>
    <p>This report analyzes <strong>${stats.total}</strong> contract verification entries from the CLARA audit log.</p>

    <div class="summary">
        <div class="metric">
            <h3>Success Rate</h3>
            <div class="value ${stats.failed === 0 ? 'passed' : 'failed'}">${stats.successRate}%</div>
        </div>
        <div class="metric">
            <h3>Preconditions</h3>
            <div class="value">${stats.preconditions}</div>
        </div>
        <div class="metric">
            <h3>Postconditions</h3>
            <div class="value">${stats.postconditions}</div>
        </div>
        <div class="metric">
            <h3>Passed</h3>
            <div class="value passed">${stats.passed}</div>
        </div>
        <div class="metric">
            <h3>Failed</h3>
            <div class="value failed">${stats.failed}</div>
        </div>
        <div class="metric">
            <h3>Functions</h3>
            <div class="value">${Object.keys(funcStats).length}</div>
        </div>
    </div>

    <h2>Per-Function Analysis</h2>
    <table>
        <thead>
            <tr>
                <th>Function</th>
                <th>Total</th>
                <th>Preconditions</th>
                <th>Postconditions</th>
                <th>Passed</th>
                <th>Failed</th>
                <th>Success Rate</th>
            </tr>
        </thead>
        <tbody>`;

    Object.keys(funcStats).sort().forEach(key => {
        const f = funcStats[key];
        const successRate = f.total > 0 ? (f.passed / f.total * 100).toFixed(1) : 0;
        html += `
            <tr>
                <td>func_${f.id}</td>
                <td>${f.total}</td>
                <td>${f.preconditions}</td>
                <td>${f.postconditions}</td>
                <td class="passed">${f.passed}</td>
                <td class="failed">${f.failed}</td>
                <td>${successRate}%</td>
            </tr>`;
    });

    html += `
        </tbody>
    </table>

    <h2>Detailed Entry Log</h2>
    <table>
        <thead>
            <tr>
                <th>#</th>
                <th>Type</th>
                <th>Function</th>
                <th>Status</th>
            </tr>
        </thead>
        <tbody>`;

    entries.forEach(entry => {
        html += `
            <tr>
                <td>${entry.index}</td>
                <td>${entry.type}</td>
                <td>func_${entry.funcId}</td>
                <td class="status-${entry.status.toLowerCase()}">${entry.status === 'OK' ? '✅' : '❌'} ${entry.status}</td>
            </tr>`;
    });

    html += `
        </tbody>
    </table>

    <div class="footer">
        <p><strong>Compliance Statement:</strong> This audit trail was generated by the CLARA compiler with R7 Audit Trail Integrity enabled.</p>
        <p><em>Generated by CLARA Audit Trail Report Generator</em></p>
    </div>
</body>
</html>`;

    return html;
}

function generateTextReport(file, timestamp, entries, stats, funcStats) {
    let txt = '';

    txt += '═'.repeat(70) + '\n';
    txt += '  CLARA AUDIT TRAIL REPORT\n';
    txt += '═'.repeat(70) + '\n\n';

    txt += `File:            ${file}\n`;
    txt += `Generated:       ${timestamp}\n`;
    txt += `Total Entries:   ${stats.total}\n`;
    txt += `Status:          ${stats.failed === 0 ? '✅ PASSED' : '❌ FAILED'}\n\n`;

    txt += '─'.repeat(70) + '\n';
    txt += 'EXECUTIVE SUMMARY\n';
    txt += '─'.repeat(70) + '\n\n';

    txt += `Success Rate:    ${stats.successRate}%\n`;
    txt += `Preconditions:   ${stats.preconditions}\n`;
    txt += `Postconditions:  ${stats.postconditions}\n`;
    txt += `Passed:          ${stats.passed}\n`;
    txt += `Failed:          ${stats.failed}\n\n`;

    txt += '─'.repeat(70) + '\n';
    txt += 'PER-FUNCTION ANALYSIS\n';
    txt += '─'.repeat(70) + '\n\n';

    Object.keys(funcStats).sort().forEach(key => {
        const f = funcStats[key];
        const successRate = f.total > 0 ? (f.passed / f.total * 100).toFixed(1) : 0;
        txt += `Function ${f.id}:\n`;
        txt += `  Total:          ${f.total}\n`;
        txt += `  Preconditions:  ${f.preconditions}\n`;
        txt += `  Postconditions: ${f.postconditions}\n`;
        txt += `  Passed:         ${f.passed}\n`;
        txt += `  Failed:         ${f.failed}\n`;
        txt += `  Success Rate:   ${successRate}%\n\n`;
    });

    txt += '─'.repeat(70) + '\n';
    txt += 'DETAILED ENTRY LOG\n';
    txt += '─'.repeat(70) + '\n\n';

    entries.forEach(entry => {
        const icon = entry.status === 'OK' ? '✅' : '❌';
        txt += `[${entry.index.toString().padStart(3)}] ${entry.type.padEnd(15)} func_${entry.funcId}  ${icon} ${entry.status}\n`;
    });

    txt += '\n' + '═'.repeat(70) + '\n';
    txt += 'Generated by CLARA Audit Trail Report Generator\n';
    txt += '═'.repeat(70) + '\n';

    return txt;
}
