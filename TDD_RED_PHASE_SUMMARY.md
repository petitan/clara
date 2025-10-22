# TDD RED Phase - Ownership Tracker Tests

**Date**: 2025-10-22
**Status**: ✅ RED PHASE COMPLETE
**Next**: GREEN PHASE (Implementation)

---

## Overview

Following TDD (Test-Driven Development) methodology, we first write failing tests that define the expected behavior of the ownership tracker. These tests are currently **ignored** and will be enabled as we implement each feature.

---

## Test Files Created

### 1. `tests/ownership_test.clara` (CLARA Test Programs)

Comprehensive test suite covering all ownership and borrow checking scenarios:

#### R8: Ownership Safety Tests

**Test: `test_use_after_move`**
```json
{
  "declare": "arr",
  "value": [1, 2, 3]
},
{
  "declare": "arr2",
  "value": {"move": "arr"}  // arr is moved
},
{
  "print": "arr"  // ❌ ERROR: use of moved value
}
```
**Expected**: Compiler error "use of moved value 'arr'"

**Test: `test_double_move`**
```json
{
  "declare": "arr2",
  "value": {"move": "arr"}  // First move
},
{
  "declare": "arr3",
  "value": {"move": "arr"}  // ❌ ERROR: arr already moved
}
```
**Expected**: Compiler error "use of moved value 'arr'"

**Test: `test_implicit_move_in_assignment`**
```json
{
  "declare": "arr2",
  "value": "arr"  // Implicit move (non-Copy type)
},
{
  "print": "arr"  // ❌ ERROR: arr was implicitly moved
}
```
**Expected**: Compiler error on implicit move

#### R9: Borrow Safety Tests

**Test: `test_multiple_immutable_borrows_ok`**
```json
{
  "declare": "ref1",
  "type": "&array<int32>",
  "value": {"borrow": {"variable": "arr", "mutable": false}}
},
{
  "declare": "ref2",
  "type": "&array<int32>",
  "value": {"borrow": {"variable": "arr", "mutable": false}}
}
// ✅ OK: Multiple &T allowed
```
**Expected**: Compiles successfully

**Test: `test_mutable_immutable_conflict`**
```json
{
  "declare": "ref_mut",
  "type": "&mut array<int32>",
  "value": {"borrow": {"variable": "arr", "mutable": true}}
},
{
  "declare": "ref_immut",
  "type": "&array<int32>",
  "value": {"borrow": {"variable": "arr", "mutable": false}}
}
// ❌ ERROR: cannot borrow arr as immutable while mutable borrow exists
```
**Expected**: Compiler error "cannot borrow"

**Test: `test_multiple_mutable_borrows_conflict`**
```json
{
  "declare": "ref1",
  "type": "&mut array<int32>",
  "value": {"borrow": {"variable": "arr", "mutable": true}}
},
{
  "declare": "ref2",
  "type": "&mut array<int32>",
  "value": {"borrow": {"variable": "arr", "mutable": true}}
}
// ❌ ERROR: cannot borrow arr as mutable more than once
```
**Expected**: Compiler error "cannot borrow"

#### R10: Lifetime Safety Tests

**Test: `test_borrow_after_move`**
```json
{
  "declare": "arr2",
  "value": {"move": "arr"}  // arr moved
},
{
  "declare": "ref",
  "type": "&array<int32>",
  "value": {"borrow": {"variable": "arr", "mutable": false}}
}
// ❌ ERROR: cannot borrow moved value
```
**Expected**: Compiler error "use of moved value"

**Test: `test_move_while_borrowed`**
```json
{
  "declare": "ref",
  "type": "&array<int32>",
  "value": {"borrow": {"variable": "arr", "mutable": false}}
},
{
  "declare": "arr2",
  "value": {"move": "arr"}  // ❌ ERROR: cannot move while borrowed
},
{
  "print": {"call": "__array_length", "args": ["ref"]}
}
```
**Expected**: Compiler error "cannot move while borrowed"

#### Copy Type Tests

**Test: `test_copy_types_no_move`**
```json
{
  "declare": "x",
  "type": "int32",
  "value": 42
},
{
  "declare": "y",
  "value": "x"  // Copy (not move)
},
{
  "print": "x"  // ✅ OK: x is still valid
}
```
**Expected**: Compiles successfully (Copy types don't move)

---

### 2. `tests/ownership_tests.rs` (Rust Integration Tests)

#### Integration Tests (8 tests)

All tests are **#[ignore]** marked with TDD RED phase:

1. **`test_use_after_move_detected`**
   - Verifies compiler rejects use-after-move
   - Checks error message contains "use of moved value" or "moved"

2. **`test_double_move_detected`**
   - Verifies second move of same variable fails
   - Checks error message for move-related error

3. **`test_multiple_immutable_borrows_allowed`**
   - Verifies multiple `&T` borrows are allowed
   - Should compile successfully

4. **`test_mutable_immutable_conflict_detected`**
   - Verifies `&mut T + &T` is rejected
   - Checks error contains "borrow" or "conflict"

5. **`test_multiple_mutable_borrows_detected`**
   - Verifies `&mut T + &mut T` is rejected
   - Checks for borrow conflict error

6. **`test_borrow_after_move_detected`**
   - Verifies borrow of moved value fails
   - Checks for "use of moved value"

7. **`test_move_while_borrowed_detected`**
   - Verifies move during active borrow fails
   - Checks error contains "borrowed" or "cannot move"

8. **`test_implicit_move_detected`**
   - Verifies implicit moves are tracked
   - Non-Copy type assignment should move

#### Unit Tests Placeholders (8 tests)

Tests for `OwnershipChecker` module (to be implemented):

1. `test_tracker_marks_variable_as_moved`
2. `test_tracker_detects_use_after_move`
3. `test_tracker_allows_multiple_immutable_borrows`
4. `test_tracker_rejects_mut_and_immut_borrow`
5. `test_tracker_rejects_multiple_mut_borrows`
6. `test_tracker_releases_borrows_at_scope_end`
7. `test_copy_types_are_not_moved`
8. `test_move_types_require_explicit_or_implicit_move`

---

## Test Execution Status

```bash
$ cargo test --test ownership_tests

running 17 tests
test test_use_after_move_detected ... ignored
test test_double_move_detected ... ignored
test test_multiple_immutable_borrows_allowed ... ignored
test test_mutable_immutable_conflict_detected ... ignored
test test_multiple_mutable_borrows_detected ... ignored
test test_borrow_after_move_detected ... ignored
test test_move_while_borrowed_detected ... ignored
test test_implicit_move_detected ... ignored
test test_copy_types_allowed ... ignored
test ownership_checker_tests::test_tracker_marks_variable_as_moved ... ignored
test ownership_checker_tests::test_tracker_detects_use_after_move ... ignored
test ownership_checker_tests::test_tracker_allows_multiple_immutable_borrows ... ignored
test ownership_checker_tests::test_tracker_rejects_mut_and_immut_borrow ... ignored
test ownership_checker_tests::test_tracker_rejects_multiple_mut_borrows ... ignored
test ownership_checker_tests::test_tracker_releases_borrows_at_scope_end ... ignored
test ownership_checker_tests::test_copy_types_are_not_moved ... ignored
test ownership_checker_tests::test_move_types_require_explicit_or_implicit_move ... ignored

test result: ok. 0 passed; 0 failed; 17 ignored
```

✅ **All 17 tests compile successfully and are ignored (RED phase)**

---

## TDD Methodology

### RED Phase (Current) ✅
- ✅ Write failing tests first
- ✅ Define expected behavior
- ✅ All tests marked `#[ignore]`
- ✅ Tests compile without errors

### GREEN Phase (Next) ⏭️
- [ ] Implement `OwnershipChecker` module
- [ ] Integrate into type checker
- [ ] Enable tests one by one
- [ ] Make each test pass

### REFACTOR Phase (Later) 🔄
- [ ] Optimize ownership tracking
- [ ] Improve error messages
- [ ] Clean up code

---

## Implementation Plan (GREEN Phase)

### Step 1: Create OwnershipChecker Module
**File**: `src/typechecker/ownership.rs`

```rust
/// Tracks ownership state of variables during type checking
pub struct OwnershipChecker {
    /// Variables currently owned
    owned: HashSet<String>,

    /// Variables that have been moved
    moved: HashSet<String>,

    /// Active borrows: variable -> borrow state
    borrows: HashMap<String, BorrowState>,
}

enum BorrowState {
    None,
    Immutable(usize),  // Count of immutable borrows
    Mutable,            // One mutable borrow
}
```

### Step 2: Implement Core Methods
- `mark_as_moved(var: &str)` - Mark variable as moved
- `is_moved(var: &str) -> bool` - Check if variable was moved
- `add_borrow(var: &str, mutable: bool)` - Track new borrow
- `check_can_borrow(var: &str, mutable: bool)` - Validate borrow
- `release_borrow(var: &str)` - End borrow scope

### Step 3: Integrate into TypeChecker
- Add `ownership: OwnershipChecker` field to `TypeChecker`
- Call ownership methods in `type_expression()` for Move/Borrow
- Validate on variable use

### Step 4: Enable Tests Incrementally
1. Enable `test_use_after_move_detected` → implement → pass
2. Enable `test_double_move_detected` → verify → pass
3. Enable borrow tests → implement borrow tracking → pass
4. Continue until all tests GREEN

---

## Coverage Matrix

| Rule | Test | Status | Priority |
|------|------|--------|----------|
| R8.1 | Use after move | 🔴 RED | P0 |
| R8.2 | Double move | 🔴 RED | P0 |
| R8.3 | Implicit move | 🔴 RED | P1 |
| R9.1 | Multiple &T OK | 🔴 RED | P0 |
| R9.2 | &mut T + &T conflict | 🔴 RED | P0 |
| R9.3 | &mut T + &mut T conflict | 🔴 RED | P0 |
| R10.1 | Borrow after move | 🔴 RED | P1 |
| R10.2 | Move while borrowed | 🔴 RED | P1 |
| Copy | Copy types don't move | 🔴 RED | P1 |

**P0**: Critical for MVP
**P1**: Important for Phase 2 completion

---

## Success Criteria

### RED Phase ✅
- [x] 17 tests written
- [x] All tests compile
- [x] All tests marked `#[ignore]`
- [x] Test coverage for R8, R9, R10

### GREEN Phase (Next)
- [ ] All P0 tests passing (6 tests)
- [ ] All P1 tests passing (3 tests)
- [ ] OwnershipChecker module complete
- [ ] Integration with TypeChecker
- [ ] Error messages clear and helpful

### REFACTOR Phase (Future)
- [ ] Performance: O(1) ownership checks
- [ ] Memory: Minimal overhead
- [ ] Code: Clean, documented, maintainable

---

## Estimated Effort

- **GREEN Phase**: 2-4 hours implementation
- **Testing**: Enable tests incrementally, 1-2 hours
- **Documentation**: Rustdoc comments, 30 minutes

**Total**: ~4-7 hours to Phase 2 completion

---

## References

- Design: `MEMORY_MANAGEMENT_DESIGN.md`
- Language Spec: `CLARA_LANGUAGE_SPECIFICATION.md` section 11.3
- Phase 1: `PHASE1_IMPLEMENTATION_SUMMARY.md`

---

**Status**: 🔴 **TDD RED PHASE COMPLETE - READY FOR GREEN PHASE**

Next command: Begin implementing `src/typechecker/ownership.rs`
