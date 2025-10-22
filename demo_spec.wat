(module
  ;; WASI imports for I/O
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  ;; Memory for arrays and strings
  (memory (export "memory") 1)

  ;; String Data Section
  ;; String: "\n"
  (data (i32.const 13000) "\01\00\00\00\0a")
  ;; String: "╔═══════════════════════════════════════════════════════════╗\n"
  (data (i32.const 13005) "\b8\00\00\00\e2\95\94\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\97\0a")
  ;; String: "║                                                           ║\n"
  (data (i32.const 13193) "\42\00\00\00\e2\95\91                                                           \e2\95\91\0a")
  ;; String: "║        ██████╗██╗      █████╗ ██████╗  █████╗            ║\n"
  (data (i32.const 13263) "\7b\00\00\00\e2\95\91        \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\95\97      \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97 \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97  \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97            \e2\95\91\0a")
  ;; String: "║       ██╔════╝██║     ██╔══██╗██╔══██╗██╔══██╗           ║\n"
  (data (i32.const 13390) "\87\00\00\00\e2\95\91       \e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\9d\e2\96\88\e2\96\88\e2\95\91     \e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\97           \e2\95\91\0a")
  ;; String: "║       ██║     ██║     ███████║██████╔╝███████║           ║\n"
  (data (i32.const 13529) "\7d\00\00\00\e2\95\91       \e2\96\88\e2\96\88\e2\95\91     \e2\96\88\e2\96\88\e2\95\91     \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\91\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\94\e2\95\9d\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\91           \e2\95\91\0a")
  ;; String: "║       ██║     ██║     ██╔══██║██╔══██╗██╔══██║           ║\n"
  (data (i32.const 13658) "\7d\00\00\00\e2\95\91       \e2\96\88\e2\96\88\e2\95\91     \e2\96\88\e2\96\88\e2\95\91     \e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\91\e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\91           \e2\95\91\0a")
  ;; String: "║       ╚██████╗███████╗██║  ██║██║  ██║██║  ██║           ║\n"
  (data (i32.const 13787) "\85\00\00\00\e2\95\91       \e2\95\9a\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\95\91  \e2\96\88\e2\96\88\e2\95\91\e2\96\88\e2\96\88\e2\95\91  \e2\96\88\e2\96\88\e2\95\91\e2\96\88\e2\96\88\e2\95\91  \e2\96\88\e2\96\88\e2\95\91           \e2\95\91\0a")
  ;; String: "║        ╚═════╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝           ║\n"
  (data (i32.const 13924) "\83\00\00\00\e2\95\91        \e2\95\9a\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\9d\e2\95\9a\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\9d\e2\95\9a\e2\95\90\e2\95\9d  \e2\95\9a\e2\95\90\e2\95\9d\e2\95\9a\e2\95\90\e2\95\9d  \e2\95\9a\e2\95\90\e2\95\9d\e2\95\9a\e2\95\90\e2\95\9d  \e2\95\9a\e2\95\90\e2\95\9d           \e2\95\91\0a")
  ;; String: "║           Design by Contract Language in Rust            ║\n"
  (data (i32.const 14059) "\41\00\00\00\e2\95\91           Design by Contract Language in Rust            \e2\95\91\0a")
  ;; String: "║              Compiles to WebAssembly (WASM)               ║\n"
  (data (i32.const 14128) "\42\00\00\00\e2\95\91              Compiles to WebAssembly (WASM)               \e2\95\91\0a")
  ;; String: "╚═══════════════════════════════════════════════════════════╝\n"
  (data (i32.const 14198) "\b8\00\00\00\e2\95\9a\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\9d\0a")
  ;; String: "🚀 Features:\n"
  (data (i32.const 14386) "\0f\00\00\00\f0\9f\9a\80 Features:\0a")
  ;; String: "   ✓ Design by Contract (DbC) - Preconditions & Postconditions\n"
  (data (i32.const 14405) "\41\00\00\00   \e2\9c\93 Design by Contract (DbC) - Preconditions & Postconditions\0a")
  ;; String: "   ✓ Memory Safe - Magic numbers & bounds checking\n"
  (data (i32.const 14474) "\35\00\00\00   \e2\9c\93 Memory Safe - Magic numbers & bounds checking\0a")
  ;; String: "   ✓ Arrays with runtime validation\n"
  (data (i32.const 14531) "\26\00\00\00   \e2\9c\93 Arrays with runtime validation\0a")
  ;; String: "   ✓ String literals with data section\n"
  (data (i32.const 14573) "\29\00\00\00   \e2\9c\93 String literals with data section\0a")
  ;; String: "   ✓ WASI support for I/O\n"
  (data (i32.const 14618) "\1c\00\00\00   \e2\9c\93 WASI support for I/O\0a")
  ;; String: "   ✓ Control flow: if/while/for/break/continue\n"
  (data (i32.const 14650) "\31\00\00\00   \e2\9c\93 Control flow: if/while/for/break/continue\0a")
  ;; String: "   ✓ Fast compilation (microseconds!)\n"
  (data (i32.const 14703) "\28\00\00\00   \e2\9c\93 Fast compilation (microseconds!)\0a")
  ;; String: "📊 Architecture:\n"
  (data (i32.const 14747) "\13\00\00\00\f0\9f\93\8a Architecture:\0a")
  ;; String: "   JSON Source Code (CLARA)\n"
  (data (i32.const 14770) "\1c\00\00\00   JSON Source Code (CLARA)\0a")
  ;; String: "           ↓\n"
  (data (i32.const 14802) "\0f\00\00\00           \e2\86\93\0a")
  ;; String: "      Parser (Serde)\n"
  (data (i32.const 14821) "\15\00\00\00      Parser (Serde)\0a")
  ;; String: "   Type Checker (DbC)\n"
  (data (i32.const 14846) "\16\00\00\00   Type Checker (DbC)\0a")
  ;; String: "   Code Generator (WAT)\n"
  (data (i32.const 14872) "\18\00\00\00   Code Generator (WAT)\0a")
  ;; String: "    WebAssembly Binary\n"
  (data (i32.const 14900) "\17\00\00\00    WebAssembly Binary\0a")
  ;; String: "   wasmtime / browser\n"
  (data (i32.const 14927) "\16\00\00\00   wasmtime / browser\0a")
  ;; String: "💾 Memory Layout:\n"
  (data (i32.const 14953) "\14\00\00\00\f0\9f\92\be Memory Layout:\0a")
  ;; String: "   ┌─────────────────────────────────────┐\n"
  (data (i32.const 14977) "\79\00\00\00   \e2\94\8c\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\90\0a")
  ;; String: "   │  0-3:    Reserved (iovec)          │\n"
  (data (i32.const 15102) "\2e\00\00\00   \e2\94\82  0-3:    Reserved (iovec)          \e2\94\82\0a")
  ;; String: "   ├─────────────────────────────────────┤\n"
  (data (i32.const 15152) "\79\00\00\00   \e2\94\9c\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\a4\0a")
  ;; String: "   │  4+:     Array Heap (dynamic)       │\n"
  (data (i32.const 15277) "\2f\00\00\00   \e2\94\82  4+:     Array Heap (dynamic)       \e2\94\82\0a")
  ;; String: "   │          [magic][len][data...]      │\n"
  (data (i32.const 15328) "\2f\00\00\00   \e2\94\82          [magic][len][data...]      \e2\94\82\0a")
  ;; String: "   │  8192:   String Pool (4KB)          │\n"
  (data (i32.const 15379) "\2f\00\00\00   \e2\94\82  8192:   String Pool (4KB)          \e2\94\82\0a")
  ;; String: "   │          Runtime interning          │\n"
  (data (i32.const 15430) "\2f\00\00\00   \e2\94\82          Runtime interning          \e2\94\82\0a")
  ;; String: "   │  13000:  String Data Section        │\n"
  (data (i32.const 15481) "\2f\00\00\00   \e2\94\82  13000:  String Data Section        \e2\94\82\0a")
  ;; String: "   │          [len][bytes...] literals   │\n"
  (data (i32.const 15532) "\2f\00\00\00   \e2\94\82          [len][bytes...] literals   \e2\94\82\0a")
  ;; String: "   └─────────────────────────────────────┘\n"
  (data (i32.const 15583) "\79\00\00\00   \e2\94\94\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\98\0a")
  ;; String: "🔒 Security Features:\n"
  (data (i32.const 15708) "\18\00\00\00\f0\9f\94\92 Security Features:\0a")
  ;; String: "   • Magic Numbers:  0x41525241 (Arrays)\n"
  (data (i32.const 15736) "\2b\00\00\00   \e2\80\a2 Magic Numbers:  0x41525241 (Arrays)\0a")
  ;; String: "                     0x53545247 (Strings)\n"
  (data (i32.const 15783) "\2a\00\00\00                     0x53545247 (Strings)\0a")
  ;; String: "   • Bounds Checking: All array access validated\n"
  (data (i32.const 15829) "\33\00\00\00   \e2\80\a2 Bounds Checking: All array access validated\0a")
  ;; String: "   • Pointer Validation: Range & alignment checks\n"
  (data (i32.const 15884) "\34\00\00\00   \e2\80\a2 Pointer Validation: Range & alignment checks\0a")
  ;; String: "   • Overflow Detection: Size & length limits\n"
  (data (i32.const 15940) "\30\00\00\00   \e2\80\a2 Overflow Detection: Size & length limits\0a")
  ;; String: "   • Contract Violations: Runtime unreachable\n"
  (data (i32.const 15992) "\30\00\00\00   \e2\80\a2 Contract Violations: Runtime unreachable\0a")
  ;; String: "═══════════════════════════════════════════════════════════\n"
  (data (i32.const 16044) "\b2\00\00\00\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\0a")
  ;; String: "    ⚡ This program is 100% CLARA - No JS, No HTML!\n"
  (data (i32.const 16226) "\35\00\00\00    \e2\9a\a1 This program is 100% CLARA - No JS, No HTML!\0a")
  ;; String: "    🎯 Pure JSON → WebAssembly pipeline\n"
  (data (i32.const 16283) "\2c\00\00\00    \f0\9f\8e\af Pure JSON \e2\86\92 WebAssembly pipeline\0a")
  ;; String: "    🚀 Running on wasmtime native runtime\n"
  (data (i32.const 16331) "\2c\00\00\00    \f0\9f\9a\80 Running on wasmtime native runtime\0a")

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
  (func $_start (export "_start")
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    i32.const 13000  ;; string "\n"
    call $__wasi_print
    i32.const 13005  ;; string "╔═══════════════════════════════════════════════════════════╗\n"
    call $__wasi_print
    i32.const 13193  ;; string "║                                                           ║\n"
    call $__wasi_print
    i32.const 13263  ;; string "║        ██████╗██╗      █████╗ ██████╗  █████╗            ║\n"
    call $__wasi_print
    i32.const 13390  ;; string "║       ██╔════╝██║     ██╔══██╗██╔══██╗██╔══██╗           ║\n"
    call $__wasi_print
    i32.const 13529  ;; string "║       ██║     ██║     ███████║██████╔╝███████║           ║\n"
    call $__wasi_print
    i32.const 13658  ;; string "║       ██║     ██║     ██╔══██║██╔══██╗██╔══██║           ║\n"
    call $__wasi_print
    i32.const 13787  ;; string "║       ╚██████╗███████╗██║  ██║██║  ██║██║  ██║           ║\n"
    call $__wasi_print
    i32.const 13924  ;; string "║        ╚═════╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝           ║\n"
    call $__wasi_print
    i32.const 13193  ;; string "║                                                           ║\n"
    call $__wasi_print
    i32.const 14059  ;; string "║           Design by Contract Language in Rust            ║\n"
    call $__wasi_print
    i32.const 14128  ;; string "║              Compiles to WebAssembly (WASM)               ║\n"
    call $__wasi_print
    i32.const 13193  ;; string "║                                                           ║\n"
    call $__wasi_print
    i32.const 14198  ;; string "╚═══════════════════════════════════════════════════════════╝\n"
    call $__wasi_print
    i32.const 13000  ;; string "\n"
    call $__wasi_print
    i32.const 14386  ;; string "🚀 Features:\n"
    call $__wasi_print
    i32.const 14405  ;; string "   ✓ Design by Contract (DbC) - Preconditions & Postconditions\n"
    call $__wasi_print
    i32.const 14474  ;; string "   ✓ Memory Safe - Magic numbers & bounds checking\n"
    call $__wasi_print
    i32.const 14531  ;; string "   ✓ Arrays with runtime validation\n"
    call $__wasi_print
    i32.const 14573  ;; string "   ✓ String literals with data section\n"
    call $__wasi_print
    i32.const 14618  ;; string "   ✓ WASI support for I/O\n"
    call $__wasi_print
    i32.const 14650  ;; string "   ✓ Control flow: if/while/for/break/continue\n"
    call $__wasi_print
    i32.const 14703  ;; string "   ✓ Fast compilation (microseconds!)\n"
    call $__wasi_print
    i32.const 13000  ;; string "\n"
    call $__wasi_print
    i32.const 14747  ;; string "📊 Architecture:\n"
    call $__wasi_print
    i32.const 13000  ;; string "\n"
    call $__wasi_print
    i32.const 14770  ;; string "   JSON Source Code (CLARA)\n"
    call $__wasi_print
    i32.const 14802  ;; string "           ↓\n"
    call $__wasi_print
    i32.const 14821  ;; string "      Parser (Serde)\n"
    call $__wasi_print
    i32.const 14802  ;; string "           ↓\n"
    call $__wasi_print
    i32.const 14846  ;; string "   Type Checker (DbC)\n"
    call $__wasi_print
    i32.const 14802  ;; string "           ↓\n"
    call $__wasi_print
    i32.const 14872  ;; string "   Code Generator (WAT)\n"
    call $__wasi_print
    i32.const 14802  ;; string "           ↓\n"
    call $__wasi_print
    i32.const 14900  ;; string "    WebAssembly Binary\n"
    call $__wasi_print
    i32.const 14802  ;; string "           ↓\n"
    call $__wasi_print
    i32.const 14927  ;; string "   wasmtime / browser\n"
    call $__wasi_print
    i32.const 13000  ;; string "\n"
    call $__wasi_print
    i32.const 14953  ;; string "💾 Memory Layout:\n"
    call $__wasi_print
    i32.const 13000  ;; string "\n"
    call $__wasi_print
    i32.const 14977  ;; string "   ┌─────────────────────────────────────┐\n"
    call $__wasi_print
    i32.const 15102  ;; string "   │  0-3:    Reserved (iovec)          │\n"
    call $__wasi_print
    i32.const 15152  ;; string "   ├─────────────────────────────────────┤\n"
    call $__wasi_print
    i32.const 15277  ;; string "   │  4+:     Array Heap (dynamic)       │\n"
    call $__wasi_print
    i32.const 15328  ;; string "   │          [magic][len][data...]      │\n"
    call $__wasi_print
    i32.const 15152  ;; string "   ├─────────────────────────────────────┤\n"
    call $__wasi_print
    i32.const 15379  ;; string "   │  8192:   String Pool (4KB)          │\n"
    call $__wasi_print
    i32.const 15430  ;; string "   │          Runtime interning          │\n"
    call $__wasi_print
    i32.const 15152  ;; string "   ├─────────────────────────────────────┤\n"
    call $__wasi_print
    i32.const 15481  ;; string "   │  13000:  String Data Section        │\n"
    call $__wasi_print
    i32.const 15532  ;; string "   │          [len][bytes...] literals   │\n"
    call $__wasi_print
    i32.const 15583  ;; string "   └─────────────────────────────────────┘\n"
    call $__wasi_print
    i32.const 13000  ;; string "\n"
    call $__wasi_print
    i32.const 15708  ;; string "🔒 Security Features:\n"
    call $__wasi_print
    i32.const 13000  ;; string "\n"
    call $__wasi_print
    i32.const 15736  ;; string "   • Magic Numbers:  0x41525241 (Arrays)\n"
    call $__wasi_print
    i32.const 15783  ;; string "                     0x53545247 (Strings)\n"
    call $__wasi_print
    i32.const 15829  ;; string "   • Bounds Checking: All array access validated\n"
    call $__wasi_print
    i32.const 15884  ;; string "   • Pointer Validation: Range & alignment checks\n"
    call $__wasi_print
    i32.const 15940  ;; string "   • Overflow Detection: Size & length limits\n"
    call $__wasi_print
    i32.const 15992  ;; string "   • Contract Violations: Runtime unreachable\n"
    call $__wasi_print
    i32.const 13000  ;; string "\n"
    call $__wasi_print
    i32.const 16044  ;; string "═══════════════════════════════════════════════════════════\n"
    call $__wasi_print
    i32.const 13000  ;; string "\n"
    call $__wasi_print
    i32.const 16226  ;; string "    ⚡ This program is 100% CLARA - No JS, No HTML!\n"
    call $__wasi_print
    i32.const 16283  ;; string "    🎯 Pure JSON → WebAssembly pipeline\n"
    call $__wasi_print
    i32.const 16331  ;; string "    🚀 Running on wasmtime native runtime\n"
    call $__wasi_print
    i32.const 13000  ;; string "\n"
    call $__wasi_print
    i32.const 16044  ;; string "═══════════════════════════════════════════════════════════\n"
    call $__wasi_print
    i32.const 13000  ;; string "\n"
    call $__wasi_print
  )
)