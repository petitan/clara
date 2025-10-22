(module
  ;; WASI imports for I/O
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  ;; Memory for arrays and strings
  (memory (export "memory") 1)

  ;; String Data Section
  ;; String: "\n╔═══════════════════════════════════════╗\n"
  (data (i32.const 13000) "\7d\00\00\00\0a\e2\95\94\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\97\0a")
  ;; String: "║   CLARA ANIMATED COUNTER DEMO        ║\n"
  (data (i32.const 13129) "\2d\00\00\00\e2\95\91   CLARA ANIMATED COUNTER DEMO        \e2\95\91\0a")
  ;; String: "╚═══════════════════════════════════════╝\n"
  (data (i32.const 13178) "\7c\00\00\00\e2\95\9a\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\9d\0a")
  ;; String: "\n"
  (data (i32.const 13306) "\01\00\00\00\0a")
  ;; String: "█"
  (data (i32.const 13311) "\03\00\00\00\e2\96\88")
  ;; String: "\n\n"
  (data (i32.const 13318) "\02\00\00\00\0a\0a")
  ;; String: "Fibonacci sequence:\n"
  (data (i32.const 13324) "\14\00\00\00Fibonacci sequence:\0a")
  ;; String: "\n╔═══════════════════════════════════════════════════════════╗\n"
  (data (i32.const 13348) "\b9\00\00\00\0a\e2\95\94\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\97\0a")
  ;; String: "║                                                           ║\n"
  (data (i32.const 13537) "\42\00\00\00\e2\95\91                                                           \e2\95\91\0a")
  ;; String: "║        ██████╗██╗      █████╗ ██████╗  █████╗            ║\n"
  (data (i32.const 13607) "\7b\00\00\00\e2\95\91        \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\95\97      \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97 \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97  \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97            \e2\95\91\0a")
  ;; String: "║       ██╔════╝██║     ██╔══██╗██╔══██╗██╔══██╗           ║\n"
  (data (i32.const 13734) "\87\00\00\00\e2\95\91       \e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\9d\e2\96\88\e2\96\88\e2\95\91     \e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\97           \e2\95\91\0a")
  ;; String: "║       ██║     ██║     ███████║██████╔╝███████║           ║\n"
  (data (i32.const 13873) "\7d\00\00\00\e2\95\91       \e2\96\88\e2\96\88\e2\95\91     \e2\96\88\e2\96\88\e2\95\91     \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\91\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\94\e2\95\9d\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\91           \e2\95\91\0a")
  ;; String: "║       ██║     ██║     ██╔══██║██╔══██╗██╔══██║           ║\n"
  (data (i32.const 14002) "\7d\00\00\00\e2\95\91       \e2\96\88\e2\96\88\e2\95\91     \e2\96\88\e2\96\88\e2\95\91     \e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\91\e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\91           \e2\95\91\0a")
  ;; String: "║       ╚██████╗███████╗██║  ██║██║  ██║██║  ██║           ║\n"
  (data (i32.const 14131) "\85\00\00\00\e2\95\91       \e2\95\9a\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\95\91  \e2\96\88\e2\96\88\e2\95\91\e2\96\88\e2\96\88\e2\95\91  \e2\96\88\e2\96\88\e2\95\91\e2\96\88\e2\96\88\e2\95\91  \e2\96\88\e2\96\88\e2\95\91           \e2\95\91\0a")
  ;; String: "║        ╚═════╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝           ║\n"
  (data (i32.const 14268) "\83\00\00\00\e2\95\91        \e2\95\9a\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\9d\e2\95\9a\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\9d\e2\95\9a\e2\95\90\e2\95\9d  \e2\95\9a\e2\95\90\e2\95\9d\e2\95\9a\e2\95\90\e2\95\9d  \e2\95\9a\e2\95\90\e2\95\9d\e2\95\9a\e2\95\90\e2\95\9d  \e2\95\9a\e2\95\90\e2\95\9d           \e2\95\91\0a")
  ;; String: "╚═══════════════════════════════════════════════════════════╝\n"
  (data (i32.const 14403) "\b8\00\00\00\e2\95\9a\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\9d\0a")
  ;; String: "🔢 PROGRESS BAR:\n"
  (data (i32.const 14591) "\13\00\00\00\f0\9f\94\a2 PROGRESS BAR:\0a")
  ;; String: " 100%\n\n"
  (data (i32.const 14614) "\07\00\00\00 100%\0a\0a")
  ;; String: "📊 HISTOGRAM:\n"
  (data (i32.const 14625) "\10\00\00\00\f0\9f\93\8a HISTOGRAM:\0a")
  ;; String: "10: ██████████\n"
  (data (i32.const 14645) "\23\00\00\0010: \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\0a")
  ;; String: "20: ████████████████████\n"
  (data (i32.const 14684) "\41\00\00\0020: \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\0a")
  ;; String: "30: ██████████████████████████████\n"
  (data (i32.const 14753) "\5f\00\00\0030: \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\0a")
  ;; String: "15: ███████████████\n"
  (data (i32.const 14852) "\32\00\00\0015: \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\0a")
  ;; String: " 5: █████\n"
  (data (i32.const 14906) "\14\00\00\00 5: \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\0a")
  ;; String: "🌟 STAR PATTERN:\n"
  (data (i32.const 14930) "\13\00\00\00\f0\9f\8c\9f STAR PATTERN:\0a")
  ;; String: "    *\n"
  (data (i32.const 14953) "\06\00\00\00    *\0a")
  ;; String: "   ***\n"
  (data (i32.const 14963) "\07\00\00\00   ***\0a")
  ;; String: "  *****\n"
  (data (i32.const 14974) "\08\00\00\00  *****\0a")
  ;; String: " *******\n"
  (data (i32.const 14986) "\09\00\00\00 *******\0a")
  ;; String: "*********\n"
  (data (i32.const 14999) "\0a\00\00\00*********\0a")
  ;; String: "🎨 BOX DRAWING:\n"
  (data (i32.const 15013) "\12\00\00\00\f0\9f\8e\a8 BOX DRAWING:\0a")
  ;; String: "┌─────────────────────────────┐\n"
  (data (i32.const 15035) "\5e\00\00\00\e2\94\8c\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\90\0a")
  ;; String: "│ CLARA Demo Running...       │\n"
  (data (i32.const 15133) "\24\00\00\00\e2\94\82 CLARA Demo Running...       \e2\94\82\0a")
  ;; String: "│ ✓ Arrays                    │\n"
  (data (i32.const 15173) "\26\00\00\00\e2\94\82 \e2\9c\93 Arrays                    \e2\94\82\0a")
  ;; String: "│ ✓ Strings                   │\n"
  (data (i32.const 15215) "\26\00\00\00\e2\94\82 \e2\9c\93 Strings                   \e2\94\82\0a")
  ;; String: "│ ✓ Loops                     │\n"
  (data (i32.const 15257) "\26\00\00\00\e2\94\82 \e2\9c\93 Loops                     \e2\94\82\0a")
  ;; String: "│ ✓ Contracts                 │\n"
  (data (i32.const 15299) "\26\00\00\00\e2\94\82 \e2\9c\93 Contracts                 \e2\94\82\0a")
  ;; String: "└─────────────────────────────┘\n"
  (data (i32.const 15341) "\5e\00\00\00\e2\94\94\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\80\e2\94\98\0a")
  ;; String: "⚡ This is 100% CLARA - Pure JSON!\n"
  (data (i32.const 15439) "\24\00\00\00\e2\9a\a1 This is 100% CLARA - Pure JSON!\0a")
  ;; String: "🚀 Running as WebAssembly\n"
  (data (i32.const 15479) "\1c\00\00\00\f0\9f\9a\80 Running as WebAssembly\0a")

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
  (func $count_to_20 (export "count_to_20") (result f64)
    (local $result f64)
    (local $i f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    i32.const 13000  ;; string "\n╔═══════════════════════════════════════╗\n"
    call $__wasi_print
    i32.const 13129  ;; string "║   CLARA ANIMATED COUNTER DEMO        ║\n"
    call $__wasi_print
    i32.const 13178  ;; string "╚═══════════════════════════════════════╝\n"
    call $__wasi_print
    i32.const 13306  ;; string "\n"
    call $__wasi_print
    f64.const 1
    local.set $i
    loop $for_loop_0
      local.get $i
      f64.const 21
      f64.lt
      if
        i32.const 13311  ;; string "█"
        call $__wasi_print
        local.get $i
        f64.const 1
        f64.add
        local.set $i
        br $for_loop_0
      end
    end
    i32.const 13318  ;; string "\n\n"
    call $__wasi_print
    i32.const 13324  ;; string "Fibonacci sequence:\n"
    call $__wasi_print
    f64.const 20
    local.set $result
    ;; POSTCONDITION: result == 20
    local.get $result
    f64.const 20
    f64.ne
    if
      unreachable  ;; Contract violation
    end
    local.get $result
  )
  (func $fibonacci (export "fibonacci") (param $n f64) (result f64)
    (local $result f64)
    (local $a f64)
    (local $b f64)
    (local $i f64)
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
    f64.const 0
    local.set $a
    f64.const 1
    local.set $b
    f64.const 0
    local.set $i
    f64.const 0
    local.set $temp
    local.get $n
    f64.const 1
    f64.lt
    if
      f64.const 0
      return
    end
    f64.const 2
    local.set $i
    loop $for_loop_1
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
        br $for_loop_1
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
  (func $_start (export "_start")
    (local $i f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    i32.const 13348  ;; string "\n╔═══════════════════════════════════════════════════════════╗\n"
    call $__wasi_print
    i32.const 13537  ;; string "║                                                           ║\n"
    call $__wasi_print
    i32.const 13607  ;; string "║        ██████╗██╗      █████╗ ██████╗  █████╗            ║\n"
    call $__wasi_print
    i32.const 13734  ;; string "║       ██╔════╝██║     ██╔══██╗██╔══██╗██╔══██╗           ║\n"
    call $__wasi_print
    i32.const 13873  ;; string "║       ██║     ██║     ███████║██████╔╝███████║           ║\n"
    call $__wasi_print
    i32.const 14002  ;; string "║       ██║     ██║     ██╔══██║██╔══██╗██╔══██║           ║\n"
    call $__wasi_print
    i32.const 14131  ;; string "║       ╚██████╗███████╗██║  ██║██║  ██║██║  ██║           ║\n"
    call $__wasi_print
    i32.const 14268  ;; string "║        ╚═════╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝           ║\n"
    call $__wasi_print
    i32.const 13537  ;; string "║                                                           ║\n"
    call $__wasi_print
    i32.const 14403  ;; string "╚═══════════════════════════════════════════════════════════╝\n"
    call $__wasi_print
    i32.const 13306  ;; string "\n"
    call $__wasi_print
    i32.const 14591  ;; string "🔢 PROGRESS BAR:\n"
    call $__wasi_print
    f64.const 1
    local.set $i
    loop $for_loop_2
      local.get $i
      f64.const 51
      f64.lt
      if
        i32.const 13311  ;; string "█"
        call $__wasi_print
        local.get $i
        f64.const 1
        f64.add
        local.set $i
        br $for_loop_2
      end
    end
    i32.const 14614  ;; string " 100%\n\n"
    call $__wasi_print
    i32.const 14625  ;; string "📊 HISTOGRAM:\n"
    call $__wasi_print
    i32.const 14645  ;; string "10: ██████████\n"
    call $__wasi_print
    i32.const 14684  ;; string "20: ████████████████████\n"
    call $__wasi_print
    i32.const 14753  ;; string "30: ██████████████████████████████\n"
    call $__wasi_print
    i32.const 14852  ;; string "15: ███████████████\n"
    call $__wasi_print
    i32.const 14906  ;; string " 5: █████\n"
    call $__wasi_print
    i32.const 13306  ;; string "\n"
    call $__wasi_print
    i32.const 14930  ;; string "🌟 STAR PATTERN:\n"
    call $__wasi_print
    i32.const 14953  ;; string "    *\n"
    call $__wasi_print
    i32.const 14963  ;; string "   ***\n"
    call $__wasi_print
    i32.const 14974  ;; string "  *****\n"
    call $__wasi_print
    i32.const 14986  ;; string " *******\n"
    call $__wasi_print
    i32.const 14999  ;; string "*********\n"
    call $__wasi_print
    i32.const 13306  ;; string "\n"
    call $__wasi_print
    i32.const 15013  ;; string "🎨 BOX DRAWING:\n"
    call $__wasi_print
    i32.const 15035  ;; string "┌─────────────────────────────┐\n"
    call $__wasi_print
    i32.const 15133  ;; string "│ CLARA Demo Running...       │\n"
    call $__wasi_print
    i32.const 15173  ;; string "│ ✓ Arrays                    │\n"
    call $__wasi_print
    i32.const 15215  ;; string "│ ✓ Strings                   │\n"
    call $__wasi_print
    i32.const 15257  ;; string "│ ✓ Loops                     │\n"
    call $__wasi_print
    i32.const 15299  ;; string "│ ✓ Contracts                 │\n"
    call $__wasi_print
    i32.const 15341  ;; string "└─────────────────────────────┘\n"
    call $__wasi_print
    i32.const 13306  ;; string "\n"
    call $__wasi_print
    i32.const 15439  ;; string "⚡ This is 100% CLARA - Pure JSON!\n"
    call $__wasi_print
    i32.const 15479  ;; string "🚀 Running as WebAssembly\n"
    call $__wasi_print
    i32.const 13306  ;; string "\n"
    call $__wasi_print
  )
)