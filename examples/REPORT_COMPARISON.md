# Audit Report Format Comparison

## 🔍 Same Data, 3 Different Presentations

### Quick Reference Table

| Feature | Markdown | HTML | Text |
|---------|----------|------|------|
| **File Extension** | `.md` | `.html` | `.txt` |
| **Best For** | GitHub, docs | Dashboards | Logs, CI/CD |
| **Viewing** | GitHub, editors | Browser | Terminal, any editor |
| **Styling** | GitHub rendering | Full CSS | ASCII art |
| **File Size** | ~2 KB | ~4 KB | ~1 KB |
| **Interactive** | No | Yes (hover) | No |
| **Printable** | Via GitHub | Yes (PDF export) | Via terminal |
| **Version Control** | ✅ Excellent | ⚠️ OK | ✅ Excellent |
| **Automation** | ✅ Easy to parse | ⚠️ Need HTML parser | ✅ Very easy |

---

## 📝 Markdown Format

**Pros:**
- ✅ Perfect for GitHub repositories
- ✅ Easy to diff in git
- ✅ Readable in plain text
- ✅ Can be converted to other formats (pandoc)
- ✅ Embedded in PR comments/issues

**Cons:**
- ❌ Requires GitHub or Markdown viewer
- ❌ No color coding (depends on renderer)
- ❌ Tables can be hard to read in plain text

**Best Use Cases:**
- GitHub Actions summary (`$GITHUB_STEP_SUMMARY`)
- Documentation in repository
- Commit messages
- Issue tracking

**Example Output:**
```markdown
# CLARA Audit Trail Report

**File:** `examples/audit_demo.audit.log`
**Status:** ✅ PASSED

### Key Metrics
- **Success Rate:** 100.00%
- **Preconditions:** 2 (50.0%)

### ✅ Function 0
| Metric | Value |
|--------|-------|
| Total  | 2     |
| Passed | 2     |
```

---

## 🌐 HTML Format

**Pros:**
- ✅ Beautiful visual presentation
- ✅ Color-coded (green/red for pass/fail)
- ✅ Grid layout with cards
- ✅ Interactive (hover effects)
- ✅ Professional for management
- ✅ Print to PDF
- ✅ Works offline (no external CSS)

**Cons:**
- ❌ Harder to diff in git
- ❌ Requires browser to view
- ❌ Larger file size

**Best Use Cases:**
- Executive dashboards
- Compliance reports for auditors
- Email attachments
- Management presentations
- Regulatory documentation

**Visual Elements:**
```
┌─────────────┐
│ Success     │  <- Card with colored number
│   Rate      │
│             │
│  100.00%    │  <- 32px bold, green if pass
└─────────────┘

Table with hover effects:
────────────────────────────
Function │ Passed │ Failed
────────────────────────────
func_0   │   2    │   0     <- Hover = highlight
────────────────────────────
```

---

## 📄 Text Format

**Pros:**
- ✅ Works everywhere (terminal, logs, etc.)
- ✅ Easy to parse with scripts
- ✅ Smallest file size
- ✅ No dependencies
- ✅ Perfect for automation
- ✅ grep-friendly

**Cons:**
- ❌ No colors (unless terminal supports ANSI)
- ❌ Less visually appealing
- ❌ Fixed-width formatting

**Best Use Cases:**
- CI/CD pipeline logs
- Automated testing output
- Server logs
- Email in plain text
- Quick terminal review

**Example Output:**
```
══════════════════════════════════════════════
  CLARA AUDIT TRAIL REPORT
══════════════════════════════════════════════

File:            examples/audit_demo.audit.log
Status:          ✅ PASSED

──────────────────────────────────────────────
EXECUTIVE SUMMARY
──────────────────────────────────────────────

Success Rate:    100.00%
Preconditions:   2
Postconditions:  2
```

---

## 🎯 Recommendation by Use Case

### For GitHub Workflows
```bash
# Save to GitHub Actions summary
node tools/generate_audit_report.js audit.log \
  --format markdown > $GITHUB_STEP_SUMMARY
```

### For Management/Compliance
```bash
# Generate HTML for email/dashboard
node tools/generate_audit_report.js audit.log \
  --format html \
  --output compliance_$(date +%Y%m%d).html
```

### For CI/CD Logs
```bash
# Text output to pipeline logs
node tools/generate_audit_report.js audit.log \
  --format text | tee build.log
```

### For Automated Testing
```bash
# Parse text output for failures
node tools/generate_audit_report.js audit.log --format text | \
  grep "Failed:" | \
  awk '{print $2}' | \
  xargs -I {} test {} -eq 0
```

---

## 📊 Real-World Example

### Scenario: Contract Violation Detected

**Markdown** - In GitHub PR comment:
```markdown
## ❌ Contract Violation Detected

**Function:** func_2
**Type:** POSTCONDITION
**Status:** FAILED

### Summary
- Success Rate: 75.00%
- Failed: 1/4 checks

[View full report](./audit_report.html)
```

**HTML** - Email to team lead:
```html
<div style="background: #fee; padding: 15px;">
  <h2 style="color: #c00;">❌ Contract Violation</h2>
  <p><strong>Success Rate:</strong> <span style="color: #c00; font-size: 24px;">75.00%</span></p>
  <p>1 postcondition failed in func_2</p>
</div>
```

**Text** - Terminal alert:
```
══════════════════════════════════════════════
  ⚠️  ALERT: CONTRACT VIOLATION
══════════════════════════════════════════════
Failed:          1
Success Rate:    75.00%
Action Required: Review func_2 postcondition
══════════════════════════════════════════════
```

---

## 🔧 Combining Formats

**Smart Workflow:**

1. **Generate all 3 formats** for archival:
```bash
LOG=audit.log
BASE=report_$(date +%Y%m%d_%H%M%S)

node tools/generate_audit_report.js $LOG --format markdown --output ${BASE}.md
node tools/generate_audit_report.js $LOG --format html --output ${BASE}.html
node tools/generate_audit_report.js $LOG --format text --output ${BASE}.txt
```

2. **Use the right format** for each audience:
- **Developers**: Markdown (in Git)
- **Managers**: HTML (via email)
- **Automation**: Text (parsing)

3. **Archive together**:
```bash
tar -czf audit_reports_$(date +%Y%m%d).tar.gz report_*.*
```

---

**Conclusion:** Pick the format that matches your audience and workflow. All three contain the exact same data, just presented differently.
