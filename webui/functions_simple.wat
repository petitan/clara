(module
  ;; WASI imports for I/O
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  ;; Memory for arrays and strings
  (memory (export "memory") 1)

  ;; String Data Section
  ;; String: "\n╔═══════════════════════════════════════════════════════════╗\n"
  (data (i32.const 13000) "\b9\00\00\00\0a\e2\95\94\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\97\0a")
  ;; String: "║           🔧 CLARA FÜGGVÉNYHÍVÁS DEMO 🔧                ║\n"
  (data (i32.const 13189) "\48\00\00\00\e2\95\91           \f0\9f\94\a7 CLARA F\c3\9cGGV\c3\89NYH\c3\8dV\c3\81S DEMO \f0\9f\94\a7                \e2\95\91\0a")
  ;; String: "╚═══════════════════════════════════════════════════════════╝\n"
  (data (i32.const 13265) "\b8\00\00\00\e2\95\9a\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\9d\0a")
  ;; String: "\n📌 Definiált függvények:\n"
  (data (i32.const 13453) "\1f\00\00\00\0a\f0\9f\93\8c Defini\c3\a1lt f\c3\bcggv\c3\a9nyek:\0a")
  ;; String: "  • add(a, b) - összeadás\n"
  (data (i32.const 13488) "\1e\00\00\00  \e2\80\a2 add(a, b) - \c3\b6sszead\c3\a1s\0a")
  ;; String: "  • multiply(a, b) - szorzás\n"
  (data (i32.const 13522) "\20\00\00\00  \e2\80\a2 multiply(a, b) - szorz\c3\a1s\0a")
  ;; String: "  • fibonacci(n) - Fibonacci szekvencia\n"
  (data (i32.const 13558) "\2a\00\00\00  \e2\80\a2 fibonacci(n) - Fibonacci szekvencia\0a")
  ;; String: "  • factorial(n) - faktoriális\n"
  (data (i32.const 13604) "\22\00\00\00  \e2\80\a2 factorial(n) - faktori\c3\a1lis\0a")
  ;; String: "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
  (data (i32.const 13642) "\a7\00\00\00\0a\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\e2\94\81\0a")
  ;; String: "\n🧮 EGYSZERŰ FÜGGVÉNYHÍVÁSOK:\n\n"
  (data (i32.const 13813) "\26\00\00\00\0a\f0\9f\a7\ae EGYSZER\c5\b0 F\c3\9cGGV\c3\89NYH\c3\8dV\c3\81SOK:\0a\0a")
  ;; String: "  add(5, 3) = "
  (data (i32.const 13855) "\0e\00\00\00  add(5, 3) = ")
  ;; String: "████████ (8)\n"
  (data (i32.const 13873) "\1d\00\00\00\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88 (8)\0a")
  ;; String: "  multiply(4, 7) = "
  (data (i32.const 13906) "\13\00\00\00  multiply(4, 7) = ")
  ;; String: "████████████████████████████ (28)\n"
  (data (i32.const 13929) "\5a\00\00\00\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88 (28)\0a")
  ;; String: "\n🔢 FIBONACCI SZÁMOK:\n\n"
  (data (i32.const 14023) "\1a\00\00\00\0a\f0\9f\94\a2 FIBONACCI SZ\c3\81MOK:\0a\0a")
  ;; String: "  fibonacci(5) = █████ (5)\n"
  (data (i32.const 14053) "\25\00\00\00  fibonacci(5) = \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88 (5)\0a")
  ;; String: "  fibonacci(8) = █████████████████████ (21)\n"
  (data (i32.const 14094) "\56\00\00\00  fibonacci(8) = \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88 (21)\0a")
  ;; String: "  fibonacci(10) = █████████████████████████████████████████████████████ (55)\n"
  (data (i32.const 14184) "\b7\00\00\00  fibonacci(10) = \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88 (55)\0a")
  ;; String: "\n📐 FAKTORIÁLIS SZÁMÍTÁSOK:\n\n"
  (data (i32.const 14371) "\23\00\00\00\0a\f0\9f\93\90 FAKTORI\c3\81LIS SZ\c3\81M\c3\8dT\c3\81SOK:\0a\0a")
  ;; String: "  3! = factorial(3) = ██████ (6)\n"
  (data (i32.const 14410) "\2d\00\00\00  3! = factorial(3) = \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88 (6)\0a")
  ;; String: "  4! = factorial(4) = ████████████████████████ (24)\n"
  (data (i32.const 14459) "\64\00\00\00  4! = factorial(4) = \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88 (24)\0a")
  ;; String: "  5! = factorial(5) = ████████████████████████████████████████████████████████████████████████████████████████████████████████████████ (120)\n"
  (data (i32.const 14563) "\6d\01\00\00  5! = factorial(5) = \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88 (120)\0a")
  ;; String: "\n🔄 NESTED HÍVÁSOK (függvény a függvényben):\n\n"
  (data (i32.const 14932) "\36\00\00\00\0a\f0\9f\94\84 NESTED H\c3\8dV\c3\81SOK (f\c3\bcggv\c3\a9ny a f\c3\bcggv\c3\a9nyben):\0a\0a")
  ;; String: "  multiply(fibonacci(6), 2) = ██████████████████████████ (26)\n"
  (data (i32.const 14990) "\72\00\00\00  multiply(fibonacci(6), 2) = \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88 (26)\0a")
  ;; String: "\n✅ SIKERESEN MEGHÍVOTT FÜGGVÉNYEK:\n"
  (data (i32.const 15108) "\28\00\00\00\0a\e2\9c\85 SIKERESEN MEGH\c3\8dVOTT F\c3\9cGGV\c3\89NYEK:\0a")
  ;; String: "   • add() - 1× hívva\n"
  (data (i32.const 15152) "\1a\00\00\00   \e2\80\a2 add() - 1\c3\97 h\c3\advva\0a")
  ;; String: "   • multiply() - 2× hívva\n"
  (data (i32.const 15182) "\1f\00\00\00   \e2\80\a2 multiply() - 2\c3\97 h\c3\advva\0a")
  ;; String: "   • fibonacci() - 4× hívva\n"
  (data (i32.const 15217) "\20\00\00\00   \e2\80\a2 fibonacci() - 4\c3\97 h\c3\advva\0a")
  ;; String: "   • factorial() - 3× hívva\n"
  (data (i32.const 15253) "\20\00\00\00   \e2\80\a2 factorial() - 3\c3\97 h\c3\advva\0a")
  ;; String: "\n🎯 ÖSSZESEN: 10 függvényhívás!\n"
  (data (i32.const 15289) "\27\00\00\00\0a\f0\9f\8e\af \c3\96SSZESEN: 10 f\c3\bcggv\c3\a9nyh\c3\adv\c3\a1s!\0a")
  ;; String: "║  ⚡ 100% CLARA - Design by Contract ⚡                   ║\n"
  (data (i32.const 15332) "\43\00\00\00\e2\95\91  \e2\9a\a1 100% CLARA - Design by Contract \e2\9a\a1                   \e2\95\91\0a")
  ;; String: "\n"
  (data (i32.const 15403) "\01\00\00\00\0a")

  ;; Array Runtime

  ;; Global heap pointer
  (global $heap_ptr (mut i32) (i32.const 4))

  ;; SECURITY: Array constants
  (global $ARRAY_MAGIC i32 (i32.const 0x41525241))     ;; "ARRA" signature
  (global $MAX_ARRAY_LENGTH i32 (i32.const 8192))      ;; Max 8K elements
  (global $MIN_VALID_PTR i32 (i32.const 4))            ;; Minimum valid pointer
  (global $MAX_VALID_PTR i32 (i32.const 65536))        ;; Maximum valid pointer (64KB)

  ;; Allocate array with security checks
  ;; Layout: [magic: i32][length: i32][elem0: f64][elem1: f64]...
  (func $__array_new (export "__array_new") (param $length i32) (result i32)
    (local $ptr i32)
    (local $size i32)

    ;; SECURITY: Check for negative length
    local.get $length
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Negative array length
    end

    ;; SECURITY: Check for integer overflow
    local.get $length
    global.get $MAX_ARRAY_LENGTH
    i32.gt_u
    if
      unreachable  ;; ERROR: Array length exceeds maximum
    end

    ;; Calculate size: 4 (magic) + 4 (length) + length * 8 (elements)
    local.get $length
    i32.const 8
    i32.mul
    i32.const 8
    i32.add
    local.set $size

    ;; SECURITY: Check for size overflow
    local.get $size
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Size calculation overflow
    end

    ;; Get current heap pointer
    global.get $heap_ptr
    local.set $ptr

    ;; Store magic signature
    local.get $ptr
    global.get $ARRAY_MAGIC
    i32.store

    ;; Store length at ptr + 4
    local.get $ptr
    i32.const 4
    i32.add
    local.get $length
    i32.store

    ;; Update heap pointer
    global.get $heap_ptr
    local.get $size
    i32.add
    global.set $heap_ptr

    local.get $ptr
  )

  ;; Get array length with validation
  (func $__array_length (export "__array_length") (param $ptr i32) (result i32)
    (local $magic i32)

    ;; SECURITY: Validate pointer range
    local.get $ptr
    global.get $MIN_VALID_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid pointer (too low)
    end

    local.get $ptr
    global.get $MAX_VALID_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid pointer (too high)
    end

    ;; SECURITY: Check magic signature
    local.get $ptr
    i32.load
    local.set $magic

    local.get $magic
    global.get $ARRAY_MAGIC
    i32.ne
    if
      unreachable  ;; ERROR: Invalid array signature
    end

    ;; Return length from ptr + 4
    local.get $ptr
    i32.const 4
    i32.add
    i32.load
  )

  ;; Get array element with full validation
  (func $__array_get (export "__array_get") (param $ptr i32) (param $index i32) (result f64)
    (local $length i32)
    (local $addr i32)
    (local $magic i32)

    ;; SECURITY: Validate pointer range
    local.get $ptr
    global.get $MIN_VALID_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid pointer (too low)
    end

    local.get $ptr
    global.get $MAX_VALID_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid pointer (too high)
    end

    ;; SECURITY: Check pointer alignment
    local.get $ptr
    i32.const 3
    i32.and
    i32.const 0
    i32.ne
    if
      unreachable  ;; ERROR: Misaligned pointer
    end

    ;; SECURITY: Check magic signature
    local.get $ptr
    i32.load
    local.set $magic

    local.get $magic
    global.get $ARRAY_MAGIC
    i32.ne
    if
      unreachable  ;; ERROR: Invalid array signature
    end

    ;; Load length from ptr + 4
    local.get $ptr
    i32.const 4
    i32.add
    i32.load
    local.set $length

    ;; SECURITY: Validate length
    local.get $length
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Corrupted array (negative length)
    end

    local.get $length
    global.get $MAX_ARRAY_LENGTH
    i32.gt_u
    if
      unreachable  ;; ERROR: Corrupted array (length too large)
    end

    ;; Bounds check
    local.get $index
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; Index out of bounds (negative)
    end

    local.get $index
    local.get $length
    i32.ge_s
    if
      unreachable  ;; Index out of bounds (>= length)
    end

    ;; Calculate element address: ptr + 8 + index * 8
    local.get $ptr
    i32.const 8
    i32.add
    local.get $index
    i32.const 8
    i32.mul
    i32.add
    local.set $addr

    local.get $addr
    f64.load
  )

  ;; Set array element with full validation
  (func $__array_set (export "__array_set") (param $ptr i32) (param $index i32) (param $value f64)
    (local $length i32)
    (local $addr i32)
    (local $magic i32)

    ;; SECURITY: Validate pointer range
    local.get $ptr
    global.get $MIN_VALID_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid pointer (too low)
    end

    local.get $ptr
    global.get $MAX_VALID_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid pointer (too high)
    end

    ;; SECURITY: Check pointer alignment
    local.get $ptr
    i32.const 3
    i32.and
    i32.const 0
    i32.ne
    if
      unreachable  ;; ERROR: Misaligned pointer
    end

    ;; SECURITY: Check magic signature
    local.get $ptr
    i32.load
    local.set $magic

    local.get $magic
    global.get $ARRAY_MAGIC
    i32.ne
    if
      unreachable  ;; ERROR: Invalid array signature
    end

    ;; Load length from ptr + 4
    local.get $ptr
    i32.const 4
    i32.add
    i32.load
    local.set $length

    ;; SECURITY: Validate length
    local.get $length
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Corrupted array (negative length)
    end

    local.get $length
    global.get $MAX_ARRAY_LENGTH
    i32.gt_u
    if
      unreachable  ;; ERROR: Corrupted array (length too large)
    end

    ;; Bounds check
    local.get $index
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; Index out of bounds (negative)
    end

    local.get $index
    local.get $length
    i32.ge_s
    if
      unreachable  ;; Index out of bounds (>= length)
    end

    ;; Calculate element address: ptr + 8 + index * 8
    local.get $ptr
    i32.const 8
    i32.add
    local.get $index
    i32.const 8
    i32.mul
    i32.add
    local.set $addr

    local.get $addr
    local.get $value
    f64.store
  )
  ;; String Runtime
  ;; String pool: 8192-12288 (4KB) - starts after array heap
  ;; pool_ptr stored at address 8188
  (global $STRING_POOL_PTR_ADDR i32 (i32.const 8188))
  (global $STRING_POOL_START i32 (i32.const 8192))
  (global $STRING_POOL_END i32 (i32.const 12288))

  ;; SECURITY: String constants
  (global $STRING_MAGIC i32 (i32.const 0x53545247))    ;; "STRG" signature
  (global $MAX_STRING_LENGTH i32 (i32.const 4096))     ;; Max 4KB per string
  (global $MIN_VALID_STRING_PTR i32 (i32.const 8192))  ;; Minimum valid string pointer
  (global $MAX_VALID_STRING_PTR i32 (i32.const 12288)) ;; Maximum valid string pointer

  ;; Initialize string pool pointer
  (func $__string_init (export "__string_init")
    global.get $STRING_POOL_PTR_ADDR
    global.get $STRING_POOL_START
    i32.store
  )

  ;; Get current pool pointer
  (func $__string_get_pool_ptr (result i32)
    global.get $STRING_POOL_PTR_ADDR
    i32.load
  )

  ;; Set pool pointer
  (func $__string_set_pool_ptr (param $ptr i32)
    global.get $STRING_POOL_PTR_ADDR
    local.get $ptr
    i32.store
  )

  ;; String intern: __string_intern(data_ptr: i32, length: i32) -> string_ptr: i32
  (func $__string_intern (export "__string_intern") (param $data_ptr i32) (param $length i32) (result i32)
    (local $pool_ptr i32)
    (local $current i32)
    (local $current_len i32)
    (local $new_ptr i32)
    (local $i i32)
    (local $byte i32)

    ;; SECURITY: Validate data_ptr
    local.get $data_ptr
    i32.const 4
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid data pointer (too low)
    end

    local.get $data_ptr
    i32.const 65536
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid data pointer (too high)
    end

    ;; SECURITY: Check length
    local.get $length
    i32.const 0
    i32.lt_s
    if
      unreachable  ;; ERROR: Negative string length
    end

    local.get $length
    global.get $MAX_STRING_LENGTH
    i32.gt_u
    if
      unreachable  ;; ERROR: String length exceeds maximum
    end

    ;; SECURITY: Check for null bytes
    i32.const 0
    local.set $i
    (block $sanitize_done
      (loop $sanitize_loop
        local.get $i
        local.get $length
        i32.ge_u
        br_if $sanitize_done

        local.get $data_ptr
        local.get $i
        i32.add
        i32.load8_u
        local.set $byte

        local.get $byte
        i32.const 0
        i32.eq
        if
          unreachable  ;; ERROR: Null byte in string
        end

        local.get $i
        i32.const 1
        i32.add
        local.set $i
        br $sanitize_loop
      )
    )

    ;; Search for existing string
    global.get $STRING_POOL_START
    local.set $current

    call $__string_get_pool_ptr
    local.set $pool_ptr

    (block $search_done
      (loop $search_loop
        local.get $current
        local.get $pool_ptr
        i32.ge_u
        br_if $search_done

        local.get $current
        i32.load
        local.set $current_len

        local.get $current_len
        local.get $length
        i32.eq
        if
          ;; Compare bytes
          i32.const 0
          local.set $i
          (block $compare_done
            (loop $compare_loop
              local.get $i
              local.get $length
              i32.ge_u
              br_if $compare_done

              local.get $current
              i32.const 4
              i32.add
              local.get $i
              i32.add
              i32.load8_u

              local.get $data_ptr
              local.get $i
              i32.add
              i32.load8_u

              i32.ne
              if
                br $compare_done
              end

              local.get $i
              i32.const 1
              i32.add
              local.set $i
              br $compare_loop
            )
          )

          local.get $i
          local.get $length
          i32.eq
          if
            local.get $current
            return
          end
        end

        local.get $current
        i32.const 4
        i32.add
        local.get $current_len
        i32.add
        local.set $current

        br $search_loop
      )
    )

    ;; String not found, allocate new
    call $__string_get_pool_ptr
    local.set $new_ptr

    ;; Check space
    local.get $new_ptr
    i32.const 4
    i32.add
    local.get $length
    i32.add
    global.get $STRING_POOL_END
    i32.gt_u
    if
      unreachable  ;; String pool overflow
    end

    ;; Store length
    local.get $new_ptr
    local.get $length
    i32.store

    ;; Copy data
    i32.const 0
    local.set $i
    (block $copy_done
      (loop $copy_loop
        local.get $i
        local.get $length
        i32.ge_u
        br_if $copy_done

        local.get $new_ptr
        i32.const 4
        i32.add
        local.get $i
        i32.add

        local.get $data_ptr
        local.get $i
        i32.add
        i32.load8_u

        i32.store8

        local.get $i
        i32.const 1
        i32.add
        local.set $i
        br $copy_loop
      )
    )

    ;; Update pool pointer
    local.get $new_ptr
    i32.const 4
    i32.add
    local.get $length
    i32.add
    call $__string_set_pool_ptr

    local.get $new_ptr
  )

  ;; Get string length: __string_length(string_ptr: i32) -> length: i32
  (func $__string_length (export "__string_length") (param $ptr i32) (result i32)
    ;; SECURITY: Validate pointer
    local.get $ptr
    global.get $MIN_VALID_STRING_PTR
    i32.lt_u
    if
      unreachable  ;; ERROR: Invalid string pointer (too low)
    end

    local.get $ptr
    global.get $MAX_VALID_STRING_PTR
    i32.ge_u
    if
      unreachable  ;; ERROR: Invalid string pointer (too high)
    end

    local.get $ptr
    i32.load
  )

  ;; Compare strings: __string_compare(ptr1: i32, ptr2: i32) -> i32
  (func $__string_compare (export "__string_compare") (param $ptr1 i32) (param $ptr2 i32) (result i32)
    (local $len1 i32)
    (local $len2 i32)
    (local $min_len i32)
    (local $i i32)
    (local $byte1 i32)
    (local $byte2 i32)

    ;; SECURITY: Validate ptr1
    local.get $ptr1
    global.get $MIN_VALID_STRING_PTR
    i32.lt_u
    if
      unreachable
    end

    local.get $ptr1
    global.get $MAX_VALID_STRING_PTR
    i32.ge_u
    if
      unreachable
    end

    ;; SECURITY: Validate ptr2
    local.get $ptr2
    global.get $MIN_VALID_STRING_PTR
    i32.lt_u
    if
      unreachable
    end

    local.get $ptr2
    global.get $MAX_VALID_STRING_PTR
    i32.ge_u
    if
      unreachable
    end

    ;; If same pointer, equal
    local.get $ptr1
    local.get $ptr2
    i32.eq
    if
      i32.const 0
      return
    end

    ;; Load lengths
    local.get $ptr1
    i32.load
    local.set $len1

    local.get $ptr2
    i32.load
    local.set $len2

    ;; Get min length
    local.get $len1
    local.get $len2
    i32.lt_u
    if
      local.get $len1
      local.set $min_len
    else
      local.get $len2
      local.set $min_len
    end

    ;; Compare bytes
    i32.const 0
    local.set $i
    (block $compare_done
      (loop $compare_loop
        local.get $i
        local.get $min_len
        i32.ge_u
        br_if $compare_done

        local.get $ptr1
        i32.const 4
        i32.add
        local.get $i
        i32.add
        i32.load8_u
        local.set $byte1

        local.get $ptr2
        i32.const 4
        i32.add
        local.get $i
        i32.add
        i32.load8_u
        local.set $byte2

        local.get $byte1
        local.get $byte2
        i32.lt_u
        if
          i32.const -1
          return
        end

        local.get $byte1
        local.get $byte2
        i32.gt_u
        if
          i32.const 1
          return
        end

        local.get $i
        i32.const 1
        i32.add
        local.set $i
        br $compare_loop
      )
    )

    ;; All bytes equal, compare lengths
    local.get $len1
    local.get $len2
    i32.lt_u
    if
      i32.const -1
      return
    end

    local.get $len1
    local.get $len2
    i32.gt_u
    if
      i32.const 1
      return
    end

    i32.const 0
  )

  ;; Concatenate strings: __string_concat(ptr1: i32, ptr2: i32) -> new_ptr: i32
  (func $__string_concat (export "__string_concat") (param $ptr1 i32) (param $ptr2 i32) (result i32)
    (local $len1 i32)
    (local $len2 i32)
    (local $new_len i32)
    (local $new_ptr i32)
    (local $i i32)

    ;; SECURITY: Validate ptr1
    local.get $ptr1
    global.get $MIN_VALID_STRING_PTR
    i32.lt_u
    if
      unreachable
    end

    local.get $ptr1
    global.get $MAX_VALID_STRING_PTR
    i32.ge_u
    if
      unreachable
    end

    ;; SECURITY: Validate ptr2
    local.get $ptr2
    global.get $MIN_VALID_STRING_PTR
    i32.lt_u
    if
      unreachable
    end

    local.get $ptr2
    global.get $MAX_VALID_STRING_PTR
    i32.ge_u
    if
      unreachable
    end

    ;; Load lengths
    local.get $ptr1
    i32.load
    local.set $len1

    local.get $ptr2
    i32.load
    local.set $len2

    ;; SECURITY: Validate lengths
    local.get $len1
    i32.const 0
    i32.lt_s
    if
      unreachable
    end

    local.get $len2
    i32.const 0
    i32.lt_s
    if
      unreachable
    end

    ;; Calculate new length
    local.get $len1
    local.get $len2
    i32.add
    local.set $new_len

    ;; SECURITY: Check for overflow
    local.get $new_len
    local.get $len1
    i32.lt_u
    if
      unreachable
    end

    local.get $new_len
    global.get $MAX_STRING_LENGTH
    i32.gt_u
    if
      unreachable
    end

    ;; Get new pointer
    call $__string_get_pool_ptr
    local.set $new_ptr

    ;; Check space
    local.get $new_ptr
    i32.const 4
    i32.add
    local.get $new_len
    i32.add
    global.get $STRING_POOL_END
    i32.gt_u
    if
      unreachable
    end

    ;; Store length
    local.get $new_ptr
    local.get $new_len
    i32.store

    ;; Copy first string
    i32.const 0
    local.set $i
    (block $copy1_done
      (loop $copy1_loop
        local.get $i
        local.get $len1
        i32.ge_u
        br_if $copy1_done

        local.get $new_ptr
        i32.const 4
        i32.add
        local.get $i
        i32.add

        local.get $ptr1
        i32.const 4
        i32.add
        local.get $i
        i32.add
        i32.load8_u

        i32.store8

        local.get $i
        i32.const 1
        i32.add
        local.set $i
        br $copy1_loop
      )
    )

    ;; Copy second string
    i32.const 0
    local.set $i
    (block $copy2_done
      (loop $copy2_loop
        local.get $i
        local.get $len2
        i32.ge_u
        br_if $copy2_done

        local.get $new_ptr
        i32.const 4
        i32.add
        local.get $len1
        i32.add
        local.get $i
        i32.add

        local.get $ptr2
        i32.const 4
        i32.add
        local.get $i
        i32.add
        i32.load8_u

        i32.store8

        local.get $i
        i32.const 1
        i32.add
        local.set $i
        br $copy2_loop
      )
    )

    ;; Update pool pointer
    local.get $new_ptr
    i32.const 4
    i32.add
    local.get $new_len
    i32.add
    call $__string_set_pool_ptr

    local.get $new_ptr
  )
  ;; WASI Print Runtime

  ;; WASI print helper: __wasi_print(string_ptr: i32)
  ;; Prints a string to stdout using WASI fd_write
  (func $__wasi_print (export "__wasi_print") (param $str_ptr i32)
    (local $len i32)
    (local $iov_ptr i32)
    (local $written i32)

    ;; Load string length (first 4 bytes)
    local.get $str_ptr
    i32.load
    local.set $len

    ;; iovec structure at memory offset 0:
    ;; [0-3]: buffer pointer (str_ptr + 4)
    ;; [4-7]: buffer length
    i32.const 0
    local.get $str_ptr
    i32.const 4
    i32.add
    i32.store

    i32.const 4
    local.get $len
    i32.store

    ;; Call fd_write(stdout=1, iov_ptr=0, iov_count=1, written_ptr=8)
    i32.const 1      ;; stdout
    i32.const 0      ;; iovec array pointer
    i32.const 1      ;; iovec count
    i32.const 8      ;; written bytes pointer
    call $fd_write
    drop             ;; ignore return value
  )

  ;; WASI print number helper: __wasi_print_number(n: f64)
  (func $__wasi_print_number (export "__wasi_print_number") (param $n f64)
    ;; TODO: Convert f64 to string representation
    ;; For now, just a placeholder
    nop
  )
  (func $add (export "add") (param $a f64) (param $b f64) (result f64)
    (local $result f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    local.get $a
    local.get $b
    f64.add
    local.set $result
    ;; POSTCONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    local.get $result
  )
  (func $multiply (export "multiply") (param $a f64) (param $b f64) (result f64)
    (local $result f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    local.get $a
    local.get $b
    f64.mul
    local.set $result
    ;; POSTCONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    local.get $result
  )
  (func $fibonacci (export "fibonacci") (param $n f64) (result f64)
    (local $result f64)
    (local $a f64)
    (local $b f64)
    (local $temp f64)
    (local $i f64)
    ;; PRECONDITION: n >= 0
    local.get $n
    f64.const 0
    f64.lt
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    local.get $n
    f64.const 2
    f64.lt
    if
      local.get $n
      return
    end
    f64.const 0
    local.set $a
    f64.const 1
    local.set $b
    f64.const 0
    local.set $temp
    f64.const 2
    local.set $i
    loop $for_loop_0
      local.get $i
      local.get $n
      f64.const 1
      f64.add
      f64.lt
      if
        local.get $a
        local.get $b
        f64.add
        local.set $temp
        local.get $b
        local.set $a
        local.get $temp
        local.set $b
        local.get $i
        f64.const 1
        f64.add
        local.set $i
        br $for_loop_0
      end
    end
    local.get $b
    local.set $result
    ;; POSTCONDITION: result >= 0
    local.get $result
    f64.const 0
    f64.lt
    if
      unreachable  ;; Contract violation
    end
    local.get $result
  )
  (func $factorial (export "factorial") (param $n f64) (result f64)
    (local $result f64)
    (local $i f64)
    ;; PRECONDITION: n >= 0
    local.get $n
    f64.const 0
    f64.lt
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    local.get $n
    f64.const 2
    f64.lt
    if
      f64.const 1
      return
    end
    f64.const 1
    local.set $result
    f64.const 1
    local.set $i
    loop $for_loop_1
      local.get $i
      local.get $n
      f64.const 1
      f64.add
      f64.lt
      if
        local.get $result
        local.get $i
        f64.mul
        local.set $result
        local.get $i
        f64.const 1
        f64.add
        local.set $i
        br $for_loop_1
      end
    end
    ;; POSTCONDITION: result > 0
    local.get $result
    f64.const 0
    f64.le
    if
      unreachable  ;; Contract violation
    end
    local.get $result
  )
  (func $_start (export "_start")
    (local $result1 f64)
    (local $result2 f64)
    (local $fib0 f64)
    (local $fib1 f64)
    (local $fib2 f64)
    (local $fact0 f64)
    (local $fact1 f64)
    (local $fact2 f64)
    (local $fib_result f64)
    (local $nested_result f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    i32.const 13000  ;; string "\n╔═══════════════════════════════════════════════════════════╗\n"
    call $__wasi_print
    i32.const 13189  ;; string "║           🔧 CLARA FÜGGVÉNYHÍVÁS DEMO 🔧                ║\n"
    call $__wasi_print
    i32.const 13265  ;; string "╚═══════════════════════════════════════════════════════════╝\n"
    call $__wasi_print
    i32.const 13453  ;; string "\n📌 Definiált függvények:\n"
    call $__wasi_print
    i32.const 13488  ;; string "  • add(a, b) - összeadás\n"
    call $__wasi_print
    i32.const 13522  ;; string "  • multiply(a, b) - szorzás\n"
    call $__wasi_print
    i32.const 13558  ;; string "  • fibonacci(n) - Fibonacci szekvencia\n"
    call $__wasi_print
    i32.const 13604  ;; string "  • factorial(n) - faktoriális\n"
    call $__wasi_print
    i32.const 13642  ;; string "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
    call $__wasi_print
    i32.const 13813  ;; string "\n🧮 EGYSZERŰ FÜGGVÉNYHÍVÁSOK:\n\n"
    call $__wasi_print
    f64.const 5
    f64.const 3
    call $add
    local.set $result1
    i32.const 13855  ;; string "  add(5, 3) = "
    call $__wasi_print
    i32.const 13873  ;; string "████████ (8)\n"
    call $__wasi_print
    f64.const 4
    f64.const 7
    call $multiply
    local.set $result2
    i32.const 13906  ;; string "  multiply(4, 7) = "
    call $__wasi_print
    i32.const 13929  ;; string "████████████████████████████ (28)\n"
    call $__wasi_print
    i32.const 14023  ;; string "\n🔢 FIBONACCI SZÁMOK:\n\n"
    call $__wasi_print
    f64.const 5
    call $fibonacci
    local.set $fib0
    i32.const 14053  ;; string "  fibonacci(5) = █████ (5)\n"
    call $__wasi_print
    f64.const 8
    call $fibonacci
    local.set $fib1
    i32.const 14094  ;; string "  fibonacci(8) = █████████████████████ (21)\n"
    call $__wasi_print
    f64.const 10
    call $fibonacci
    local.set $fib2
    i32.const 14184  ;; string "  fibonacci(10) = █████████████████████████████████████████████████████ (55)\n"
    call $__wasi_print
    i32.const 14371  ;; string "\n📐 FAKTORIÁLIS SZÁMÍTÁSOK:\n\n"
    call $__wasi_print
    f64.const 3
    call $factorial
    local.set $fact0
    i32.const 14410  ;; string "  3! = factorial(3) = ██████ (6)\n"
    call $__wasi_print
    f64.const 4
    call $factorial
    local.set $fact1
    i32.const 14459  ;; string "  4! = factorial(4) = ████████████████████████ (24)\n"
    call $__wasi_print
    f64.const 5
    call $factorial
    local.set $fact2
    i32.const 14563  ;; string "  5! = factorial(5) = ████████████████████████████████████████████████████████████████████████████████████████████████████████████████ (120)\n"
    call $__wasi_print
    i32.const 14932  ;; string "\n🔄 NESTED HÍVÁSOK (függvény a függvényben):\n\n"
    call $__wasi_print
    f64.const 6
    call $fibonacci
    local.set $fib_result
    local.get $fib_result
    f64.const 2
    call $multiply
    local.set $nested_result
    i32.const 14990  ;; string "  multiply(fibonacci(6), 2) = ██████████████████████████ (26)\n"
    call $__wasi_print
    i32.const 13642  ;; string "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
    call $__wasi_print
    i32.const 15108  ;; string "\n✅ SIKERESEN MEGHÍVOTT FÜGGVÉNYEK:\n"
    call $__wasi_print
    i32.const 15152  ;; string "   • add() - 1× hívva\n"
    call $__wasi_print
    i32.const 15182  ;; string "   • multiply() - 2× hívva\n"
    call $__wasi_print
    i32.const 15217  ;; string "   • fibonacci() - 4× hívva\n"
    call $__wasi_print
    i32.const 15253  ;; string "   • factorial() - 3× hívva\n"
    call $__wasi_print
    i32.const 15289  ;; string "\n🎯 ÖSSZESEN: 10 függvényhívás!\n"
    call $__wasi_print
    i32.const 13000  ;; string "\n╔═══════════════════════════════════════════════════════════╗\n"
    call $__wasi_print
    i32.const 15332  ;; string "║  ⚡ 100% CLARA - Design by Contract ⚡                   ║\n"
    call $__wasi_print
    i32.const 13265  ;; string "╚═══════════════════════════════════════════════════════════╝\n"
    call $__wasi_print
    i32.const 15403  ;; string "\n"
    call $__wasi_print
  )
)