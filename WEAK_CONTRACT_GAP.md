# Weak Contract Detection Gap

## 🐛 Probléma

A verifier R1 szabálya NEM detektálja a **szemantikailag gyenge** postcondition-öket.

## 📊 Teszt Eset

### Weak Postcondition (NEM detektálja!)

```json
{
  "name": "weak_postcondition",
  "params": [],  // ← NINCS BEMENET!
  "returns": "int32",
  "requires": [{"condition": true}],  // ← R1 ERROR
  "ensures": [
    {
      "condition": {"operation": "greater_equal", "operands": ["result", 0]},
      "message": "Result must be non-negative"
    }
  ]
}
```

**Verifier eredmény:**
```
❌ R1 ERROR: Precondition is trivial
✅ Postcondition: PASS (nincs hiba!)  // ← PROBLÉMA!
```

### Miért probléma?

1. **Nincs bemenet** → Hogyan kapcsolódhat az eredmény a bemenethez?
2. **Csak konstanssal hasonlít** → `result >= 0` gyenge
3. **Nincs üzleti logika** → Bármi lehet az eredmény

## 🔍 Root Cause

```rust
// src/verifier/contract_validator.rs:89
fn is_non_trivial_postcondition(&self, expr: &TypedExpression, params: &[Parameter]) -> bool {
    let mut allowed_vars: Vec<String> = params.iter().map(|p| p.name.clone()).collect();
    allowed_vars.push("result".to_string());  // ← Ez a probléma!
    self.references_any_variable(expr, &allowed_vars)
}
```

**Logika:**
- Ha szerepel `result` → Non-trivial ✅
- Ha NEM szerepel változó → Trivial ❌

**Mi hiányzik:**
- Ha CSAK `result` és KONSTANS → WEAK ⚠️
- Ha NINCS bemenet ÉS nincs local változó → WEAK ⚠️

## 📈 Contract Strength Levels

### Level 0: Triviális (Detektálja ✅)
```json
{"condition": true}
{"condition": false}
{"condition": 42}
```
→ R1 ERROR + R6 ERROR

### Level 1: Gyenge (NEM detektálja ❌)
```json
{"condition": "result >= 0"}          // Csak konstanssal
{"condition": "result <= 100"}        // Csak konstanssal
{"condition": "result != 42"}         // Magic number
```
→ **KELLENE**: R1 WARNING

### Level 2: Közepes
```json
{"condition": "result >= min_value"}  // Local változóval
{"condition": "result == count * 2"}  // Számítás local var-ral
```
→ OK, ha van értelme

### Level 3: Erős (Helyes ✅)
```json
{"condition": "result >= param1"}                // Kapcsolat bemenettel
{"condition": "result == param1 + param2"}       // Üzleti logika
{"condition": "result == write_count"}           // Ghost variable
```
→ R1 PASS

## 🎯 Javasolt Javítás

### Új szabály: R1.5 - Weak Postcondition Detection

```rust
fn is_weak_postcondition(&self, expr: &TypedExpression, params: &[Parameter], locals: &[String]) -> bool {
    // Ha nincs paraméter ÉS nincs local változó hivatkozás
    if params.is_empty() {
        return self.only_references_result_and_constants(expr);
    }

    // Ha vannak paraméterek, de csak result+konstansok
    let has_param_ref = self.references_params(expr, params);
    let has_local_ref = self.references_locals(expr, locals);

    !has_param_ref && !has_local_ref
}

fn only_references_result_and_constants(&self, expr: &TypedExpression) -> bool {
    match expr {
        TypedExpression::Variable(name) => name == "result",
        TypedExpression::Number(_) => true,
        TypedExpression::Bool(_) => true,
        TypedExpression::BinaryOp { left, right, .. } => {
            self.only_references_result_and_constants(left) &&
            self.only_references_result_and_constants(right)
        }
        _ => false
    }
}
```

### Severity Levels

```rust
pub enum Severity {
    Error,    // Triviális - lefordítást megállítja
    Warning,  // Gyenge - figyelmeztet
    Info,     // Közepes - csak információ
}
```

## 📋 Összehasonlítás

| Contract | Params | References | Current Status | Should Be |
|----------|--------|------------|----------------|-----------|
| `true` | Any | None | R1 ERROR ✅ | ERROR ✅ |
| `result >= 0` | None | result only | PASS ❌ | WARNING ⚠️ |
| `result >= 0` | Has params | result only | PASS ❌ | WARNING ⚠️ |
| `result >= x` | Has params | result + param | PASS ✅ | PASS ✅ |
| `result == count` | None | result + local | PASS ✅ | PASS ✅ |

## 🧪 Test Cases

### Should WARN

```json
// No params, only result + constant
{"name": "f1", "params": [], "ensures": [{"condition": "result >= 0"}]}

// Has params, but doesn't use them
{"name": "f2", "params": [{"name": "x", "type": "int32"}], "ensures": [{"condition": "result <= 100"}]}
```

### Should PASS

```json
// Uses param
{"name": "f3", "params": [{"name": "x", "type": "int32"}], "ensures": [{"condition": "result >= x"}]}

// Uses local (ghost variable)
{"name": "f4", "params": [], "ensures": [{"condition": "result == write_count"}]}
```

## 💡 Workaround (Jelenleg)

**Ha nincs automatikus detekció**, kód review során ellenőrizd:

1. **Van-e bemenet?** → Postcondition hivatkozik rá?
2. **Csak konstansokkal hasonlít?** → Gyenge!
3. **Van értelme?** → Mi garantálja az eredmény értékét?

## 🚀 Implementation Plan

1. **Phase 1**: Új `is_weak_postcondition()` metódus
2. **Phase 2**: Severity::Warning bevezetése
3. **Phase 3**: R1.5 szabály hozzáadása
4. **Phase 4**: Tesztek írása
5. **Phase 5**: Dokumentáció

## ✅ Konklúzió

**Jelenlegi állapot:**
- R1 triviális contracts-et detektálja ✅
- R1 gyenge contracts-et NEM detektálja ❌

**Kellene:**
- R1.5 gyenge contracts figyelmeztetés ⚠️
- Severity levels (ERROR/WARNING/INFO)
- Jobb contract minőség ellenőrzés

**Workaround:**
- Kézi code review
- Ghost variables használata (mint `write_count`)
- Paraméterek és eredmény közti kapcsolat explicit kifejezése

---

## ✅ IMPLEMENTED (2025-10-21)

**Implementation Details:**

### R1.5 Logic
```rust
// Check all postconditions
for contract in &func.ensures {
    if trivial → R1 ERROR
    else if !weak → has_strong_postcondition = true
}

// If no trivial but also no strong → R1.5 ERROR
if !has_trivial && !has_strong_postcondition {
    violations.push(R1.5 ERROR)
}
```

### Behavior
- **If ≥1 strong postcondition exists** → ✅ PASS (weak ones alongside are OK)
- **If ONLY weak postconditions** → ❌ **R1.5 ERROR** (not WARNING)

### Examples
```json
// ✅ PASS - has strong postcondition
"ensures": [
  {"condition": "result >= 0"},        // weak, but OK
  {"condition": "result == write_count"} // STRONG ✅
]

// ❌ R1.5 ERROR - only weak
"ensures": [
  {"condition": "result >= 0"}  // weak only
]
```

### Test Results
All tests updated with strong postconditions:
- `fibonacci_test.clara`: Added `result >= n`
- `arrays_test.clara`: Added `result == sum`, `result > index`, `result == max`
- `contracts_test.clara`: Added `result >= n`, `result >= x`
- `char_by_char_echo_v2.clara`: Already had `result == write_count`

---

**Status**: ✅ COMPLETED AND DEPLOYED
**Priority**: High (now enforced by default with `--verify`)
**Effort**: ~3 hours implementation
