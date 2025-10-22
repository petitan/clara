(module
  ;; WASI imports for I/O
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  ;; Memory for arrays and strings
  (memory (export "memory") 1)

  ;; String Data Section
  ;; String: "\n╔═══════════════════════════════════════════════════════════╗\n"
  (data (i32.const 13000) "\b9\00\00\00\0a\e2\95\94\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\97\0a")
  ;; String: "║        ██████╗██╗      █████╗ ██████╗  █████╗            ║\n"
  (data (i32.const 13189) "\7b\00\00\00\e2\95\91        \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\95\97      \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97 \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97  \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97            \e2\95\91\0a")
  ;; String: "║       ██╔════╝██║     ██╔══██╗██╔══██╗██╔══██╗           ║\n"
  (data (i32.const 13316) "\87\00\00\00\e2\95\91       \e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\9d\e2\96\88\e2\96\88\e2\95\91     \e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\97           \e2\95\91\0a")
  ;; String: "║       ██║     ██║     ███████║██████╔╝███████║           ║\n"
  (data (i32.const 13455) "\7d\00\00\00\e2\95\91       \e2\96\88\e2\96\88\e2\95\91     \e2\96\88\e2\96\88\e2\95\91     \e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\91\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\94\e2\95\9d\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\91           \e2\95\91\0a")
  ;; String: "║       ██║     ██║     ██╔══██║██╔══██╗██╔══██║           ║\n"
  (data (i32.const 13584) "\7d\00\00\00\e2\95\91       \e2\96\88\e2\96\88\e2\95\91     \e2\96\88\e2\96\88\e2\95\91     \e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\91\e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\95\94\e2\95\90\e2\95\90\e2\96\88\e2\96\88\e2\95\91           \e2\95\91\0a")
  ;; String: "║       ╚██████╗███████╗██║  ██║██║  ██║██║  ██║           ║\n"
  (data (i32.const 13713) "\85\00\00\00\e2\95\91       \e2\95\9a\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\95\97\e2\96\88\e2\96\88\e2\95\91  \e2\96\88\e2\96\88\e2\95\91\e2\96\88\e2\96\88\e2\95\91  \e2\96\88\e2\96\88\e2\95\91\e2\96\88\e2\96\88\e2\95\91  \e2\96\88\e2\96\88\e2\95\91           \e2\95\91\0a")
  ;; String: "║        ╚═════╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝           ║\n"
  (data (i32.const 13850) "\83\00\00\00\e2\95\91        \e2\95\9a\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\9d\e2\95\9a\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\9d\e2\95\9a\e2\95\90\e2\95\9d  \e2\95\9a\e2\95\90\e2\95\9d\e2\95\9a\e2\95\90\e2\95\9d  \e2\95\9a\e2\95\90\e2\95\9d\e2\95\9a\e2\95\90\e2\95\9d  \e2\95\9a\e2\95\90\e2\95\9d           \e2\95\91\0a")
  ;; String: "╚═══════════════════════════════════════════════════════════╝\n"
  (data (i32.const 13985) "\b8\00\00\00\e2\95\9a\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\9d\0a")
  ;; String: "\n🔥 ANIMATED VISUAL DEMO\n\n"
  (data (i32.const 14173) "\1c\00\00\00\0a\f0\9f\94\a5 ANIMATED VISUAL DEMO\0a\0a")
  ;; String: "📊 Progress Bar (50 blocks):\n["
  (data (i32.const 14205) "\20\00\00\00\f0\9f\93\8a Progress Bar (50 blocks):\0a[")
  ;; String: "█"
  (data (i32.const 14241) "\03\00\00\00\e2\96\88")
  ;; String: "] 100%\n\n"
  (data (i32.const 14248) "\08\00\00\00] 100%\0a\0a")
  ;; String: "🎨 Pyramid Pattern:\n"
  (data (i32.const 14260) "\16\00\00\00\f0\9f\8e\a8 Pyramid Pattern:\0a")
  ;; String: "          *\n"
  (data (i32.const 14286) "\0c\00\00\00          *\0a")
  ;; String: "         ***\n"
  (data (i32.const 14302) "\0d\00\00\00         ***\0a")
  ;; String: "        *****\n"
  (data (i32.const 14319) "\0e\00\00\00        *****\0a")
  ;; String: "       *******\n"
  (data (i32.const 14337) "\0f\00\00\00       *******\0a")
  ;; String: "      *********\n"
  (data (i32.const 14356) "\10\00\00\00      *********\0a")
  ;; String: "     ***********\n"
  (data (i32.const 14376) "\11\00\00\00     ***********\0a")
  ;; String: "    *************\n"
  (data (i32.const 14397) "\12\00\00\00    *************\0a")
  ;; String: "\n📈 Bar Chart:\n"
  (data (i32.const 14419) "\11\00\00\00\0a\f0\9f\93\88 Bar Chart:\0a")
  ;; String: "Data A: "
  (data (i32.const 14440) "\08\00\00\00Data A: ")
  ;; String: " 30\n"
  (data (i32.const 14452) "\04\00\00\00 30\0a")
  ;; String: "Data B: "
  (data (i32.const 14460) "\08\00\00\00Data B: ")
  ;; String: " 45\n"
  (data (i32.const 14472) "\04\00\00\00 45\0a")
  ;; String: "Data C: "
  (data (i32.const 14480) "\08\00\00\00Data C: ")
  ;; String: " 20\n"
  (data (i32.const 14492) "\04\00\00\00 20\0a")
  ;; String: "Data D: "
  (data (i32.const 14500) "\08\00\00\00Data D: ")
  ;; String: " 50\n"
  (data (i32.const 14512) "\04\00\00\00 50\0a")
  ;; String: "\n🌟 Diamond Pattern:\n"
  (data (i32.const 14520) "\17\00\00\00\0a\f0\9f\8c\9f Diamond Pattern:\0a")
  ;; String: "      ◆\n"
  (data (i32.const 14547) "\0a\00\00\00      \e2\97\86\0a")
  ;; String: "     ◆◆◆\n"
  (data (i32.const 14561) "\0f\00\00\00     \e2\97\86\e2\97\86\e2\97\86\0a")
  ;; String: "    ◆◆◆◆◆\n"
  (data (i32.const 14580) "\14\00\00\00    \e2\97\86\e2\97\86\e2\97\86\e2\97\86\e2\97\86\0a")
  ;; String: "   ◆◆◆◆◆◆◆\n"
  (data (i32.const 14604) "\19\00\00\00   \e2\97\86\e2\97\86\e2\97\86\e2\97\86\e2\97\86\e2\97\86\e2\97\86\0a")
  ;; String: "  ◆◆◆◆◆◆◆◆◆\n"
  (data (i32.const 14633) "\1e\00\00\00  \e2\97\86\e2\97\86\e2\97\86\e2\97\86\e2\97\86\e2\97\86\e2\97\86\e2\97\86\e2\97\86\0a")
  ;; String: "\n🎯 Loading Animation Frames:\n"
  (data (i32.const 14667) "\20\00\00\00\0a\f0\9f\8e\af Loading Animation Frames:\0a")
  ;; String: "Frame 1: ["
  (data (i32.const 14703) "\0a\00\00\00Frame 1: [")
  ;; String: "          ] 25%\n"
  (data (i32.const 14717) "\10\00\00\00          ] 25%\0a")
  ;; String: "Frame 2: ["
  (data (i32.const 14737) "\0a\00\00\00Frame 2: [")
  ;; String: "     ] 50%\n"
  (data (i32.const 14751) "\0b\00\00\00     ] 50%\0a")
  ;; String: "Frame 3: ["
  (data (i32.const 14766) "\0a\00\00\00Frame 3: [")
  ;; String: "] 75%\n"
  (data (i32.const 14780) "\06\00\00\00] 75%\0a")
  ;; String: "Frame 4: ["
  (data (i32.const 14790) "\0a\00\00\00Frame 4: [")
  ;; String: "] 100% ✓\n"
  (data (i32.const 14804) "\0b\00\00\00] 100% \e2\9c\93\0a")
  ;; String: "\n🔲 Grid Pattern (10x5):\n"
  (data (i32.const 14819) "\1b\00\00\00\0a\f0\9f\94\b2 Grid Pattern (10x5):\0a")
  ;; String: "▓▓"
  (data (i32.const 14850) "\06\00\00\00\e2\96\93\e2\96\93")
  ;; String: "\n"
  (data (i32.const 14860) "\01\00\00\00\0a")
  ;; String: "\n⚡ Wave Pattern:\n"
  (data (i32.const 14865) "\13\00\00\00\0a\e2\9a\a1 Wave Pattern:\0a")
  ;; String: "     ██    ██    ██    ██    ██\n"
  (data (i32.const 14888) "\34\00\00\00     \e2\96\88\e2\96\88    \e2\96\88\e2\96\88    \e2\96\88\e2\96\88    \e2\96\88\e2\96\88    \e2\96\88\e2\96\88\0a")
  ;; String: "   ██  ████  ████  ████  ████  ██\n"
  (data (i32.const 14944) "\4a\00\00\00   \e2\96\88\e2\96\88  \e2\96\88\e2\96\88\e2\96\88\e2\96\88  \e2\96\88\e2\96\88\e2\96\88\e2\96\88  \e2\96\88\e2\96\88\e2\96\88\e2\96\88  \e2\96\88\e2\96\88\e2\96\88\e2\96\88  \e2\96\88\e2\96\88\0a")
  ;; String: " ██                              ██\n"
  (data (i32.const 15022) "\2c\00\00\00 \e2\96\88\e2\96\88                              \e2\96\88\e2\96\88\0a")
  ;; String: "\n🌈 Gradient Blocks:\n"
  (data (i32.const 15070) "\17\00\00\00\0a\f0\9f\8c\88 Gradient Blocks:\0a")
  ;; String: "█████ ▓▓▓▓▓ ▒▒▒▒▒ ░░░░░      \n"
  (data (i32.const 15097) "\46\00\00\00\e2\96\88\e2\96\88\e2\96\88\e2\96\88\e2\96\88 \e2\96\93\e2\96\93\e2\96\93\e2\96\93\e2\96\93 \e2\96\92\e2\96\92\e2\96\92\e2\96\92\e2\96\92 \e2\96\91\e2\96\91\e2\96\91\e2\96\91\e2\96\91      \0a")
  ;; String: "\n═══════════════════════════════════════════════════════════\n"
  (data (i32.const 15171) "\b3\00\00\00\0a\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\0a")
  ;; String: "⚡ This is 100% CLARA - Dynamic loops creating patterns!\n"
  (data (i32.const 15354) "\3a\00\00\00\e2\9a\a1 This is 100% CLARA - Dynamic loops creating patterns!\0a")
  ;; String: "🚀 Running in WebAssembly\n"
  (data (i32.const 15416) "\1c\00\00\00\f0\9f\9a\80 Running in WebAssembly\0a")
  ;; String: "═══════════════════════════════════════════════════════════\n\n"
  (data (i32.const 15448) "\b3\00\00\00\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\e2\95\90\0a\0a")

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
    (local $p f64)
    (local $a f64)
    (local $b f64)
    (local $c f64)
    (local $d f64)
    (local $f1 f64)
    (local $f2 f64)
    (local $f3 f64)
    (local $f4 f64)
    (local $row f64)
    (local $col f64)
    ;; PRECONDITION: true
    i32.const 1
    i32.eqz
    if
      unreachable  ;; Contract violation
    end
    ;; BODY
    i32.const 13000  ;; string "\n╔═══════════════════════════════════════════════════════════╗\n"
    call $__wasi_print
    i32.const 13189  ;; string "║        ██████╗██╗      █████╗ ██████╗  █████╗            ║\n"
    call $__wasi_print
    i32.const 13316  ;; string "║       ██╔════╝██║     ██╔══██╗██╔══██╗██╔══██╗           ║\n"
    call $__wasi_print
    i32.const 13455  ;; string "║       ██║     ██║     ███████║██████╔╝███████║           ║\n"
    call $__wasi_print
    i32.const 13584  ;; string "║       ██║     ██║     ██╔══██║██╔══██╗██╔══██║           ║\n"
    call $__wasi_print
    i32.const 13713  ;; string "║       ╚██████╗███████╗██║  ██║██║  ██║██║  ██║           ║\n"
    call $__wasi_print
    i32.const 13850  ;; string "║        ╚═════╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝           ║\n"
    call $__wasi_print
    i32.const 13985  ;; string "╚═══════════════════════════════════════════════════════════╝\n"
    call $__wasi_print
    i32.const 14173  ;; string "\n🔥 ANIMATED VISUAL DEMO\n\n"
    call $__wasi_print
    i32.const 14205  ;; string "📊 Progress Bar (50 blocks):\n["
    call $__wasi_print
    f64.const 1
    local.set $p
    loop $for_loop_0
      local.get $p
      f64.const 51
      f64.lt
      if
        i32.const 14241  ;; string "█"
        call $__wasi_print
        local.get $p
        f64.const 1
        f64.add
        local.set $p
        br $for_loop_0
      end
    end
    i32.const 14248  ;; string "] 100%\n\n"
    call $__wasi_print
    i32.const 14260  ;; string "🎨 Pyramid Pattern:\n"
    call $__wasi_print
    i32.const 14286  ;; string "          *\n"
    call $__wasi_print
    i32.const 14302  ;; string "         ***\n"
    call $__wasi_print
    i32.const 14319  ;; string "        *****\n"
    call $__wasi_print
    i32.const 14337  ;; string "       *******\n"
    call $__wasi_print
    i32.const 14356  ;; string "      *********\n"
    call $__wasi_print
    i32.const 14376  ;; string "     ***********\n"
    call $__wasi_print
    i32.const 14397  ;; string "    *************\n"
    call $__wasi_print
    i32.const 14419  ;; string "\n📈 Bar Chart:\n"
    call $__wasi_print
    i32.const 14440  ;; string "Data A: "
    call $__wasi_print
    f64.const 1
    local.set $a
    loop $for_loop_1
      local.get $a
      f64.const 31
      f64.lt
      if
        i32.const 14241  ;; string "█"
        call $__wasi_print
        local.get $a
        f64.const 1
        f64.add
        local.set $a
        br $for_loop_1
      end
    end
    i32.const 14452  ;; string " 30\n"
    call $__wasi_print
    i32.const 14460  ;; string "Data B: "
    call $__wasi_print
    f64.const 1
    local.set $b
    loop $for_loop_2
      local.get $b
      f64.const 46
      f64.lt
      if
        i32.const 14241  ;; string "█"
        call $__wasi_print
        local.get $b
        f64.const 1
        f64.add
        local.set $b
        br $for_loop_2
      end
    end
    i32.const 14472  ;; string " 45\n"
    call $__wasi_print
    i32.const 14480  ;; string "Data C: "
    call $__wasi_print
    f64.const 1
    local.set $c
    loop $for_loop_3
      local.get $c
      f64.const 21
      f64.lt
      if
        i32.const 14241  ;; string "█"
        call $__wasi_print
        local.get $c
        f64.const 1
        f64.add
        local.set $c
        br $for_loop_3
      end
    end
    i32.const 14492  ;; string " 20\n"
    call $__wasi_print
    i32.const 14500  ;; string "Data D: "
    call $__wasi_print
    f64.const 1
    local.set $d
    loop $for_loop_4
      local.get $d
      f64.const 51
      f64.lt
      if
        i32.const 14241  ;; string "█"
        call $__wasi_print
        local.get $d
        f64.const 1
        f64.add
        local.set $d
        br $for_loop_4
      end
    end
    i32.const 14512  ;; string " 50\n"
    call $__wasi_print
    i32.const 14520  ;; string "\n🌟 Diamond Pattern:\n"
    call $__wasi_print
    i32.const 14547  ;; string "      ◆\n"
    call $__wasi_print
    i32.const 14561  ;; string "     ◆◆◆\n"
    call $__wasi_print
    i32.const 14580  ;; string "    ◆◆◆◆◆\n"
    call $__wasi_print
    i32.const 14604  ;; string "   ◆◆◆◆◆◆◆\n"
    call $__wasi_print
    i32.const 14633  ;; string "  ◆◆◆◆◆◆◆◆◆\n"
    call $__wasi_print
    i32.const 14604  ;; string "   ◆◆◆◆◆◆◆\n"
    call $__wasi_print
    i32.const 14580  ;; string "    ◆◆◆◆◆\n"
    call $__wasi_print
    i32.const 14561  ;; string "     ◆◆◆\n"
    call $__wasi_print
    i32.const 14547  ;; string "      ◆\n"
    call $__wasi_print
    i32.const 14667  ;; string "\n🎯 Loading Animation Frames:\n"
    call $__wasi_print
    i32.const 14703  ;; string "Frame 1: ["
    call $__wasi_print
    f64.const 1
    local.set $f1
    loop $for_loop_5
      local.get $f1
      f64.const 11
      f64.lt
      if
        i32.const 14241  ;; string "█"
        call $__wasi_print
        local.get $f1
        f64.const 1
        f64.add
        local.set $f1
        br $for_loop_5
      end
    end
    i32.const 14717  ;; string "          ] 25%\n"
    call $__wasi_print
    i32.const 14737  ;; string "Frame 2: ["
    call $__wasi_print
    f64.const 1
    local.set $f2
    loop $for_loop_6
      local.get $f2
      f64.const 21
      f64.lt
      if
        i32.const 14241  ;; string "█"
        call $__wasi_print
        local.get $f2
        f64.const 1
        f64.add
        local.set $f2
        br $for_loop_6
      end
    end
    i32.const 14751  ;; string "     ] 50%\n"
    call $__wasi_print
    i32.const 14766  ;; string "Frame 3: ["
    call $__wasi_print
    f64.const 1
    local.set $f3
    loop $for_loop_7
      local.get $f3
      f64.const 31
      f64.lt
      if
        i32.const 14241  ;; string "█"
        call $__wasi_print
        local.get $f3
        f64.const 1
        f64.add
        local.set $f3
        br $for_loop_7
      end
    end
    i32.const 14780  ;; string "] 75%\n"
    call $__wasi_print
    i32.const 14790  ;; string "Frame 4: ["
    call $__wasi_print
    f64.const 1
    local.set $f4
    loop $for_loop_8
      local.get $f4
      f64.const 41
      f64.lt
      if
        i32.const 14241  ;; string "█"
        call $__wasi_print
        local.get $f4
        f64.const 1
        f64.add
        local.set $f4
        br $for_loop_8
      end
    end
    i32.const 14804  ;; string "] 100% ✓\n"
    call $__wasi_print
    i32.const 14819  ;; string "\n🔲 Grid Pattern (10x5):\n"
    call $__wasi_print
    f64.const 1
    local.set $row
    loop $for_loop_9
      local.get $row
      f64.const 6
      f64.lt
      if
        f64.const 1
        local.set $col
        loop $for_loop_10
          local.get $col
          f64.const 11
          f64.lt
          if
            i32.const 14850  ;; string "▓▓"
            call $__wasi_print
            local.get $col
            f64.const 1
            f64.add
            local.set $col
            br $for_loop_10
          end
        end
        i32.const 14860  ;; string "\n"
        call $__wasi_print
        local.get $row
        f64.const 1
        f64.add
        local.set $row
        br $for_loop_9
      end
    end
    i32.const 14865  ;; string "\n⚡ Wave Pattern:\n"
    call $__wasi_print
    i32.const 14888  ;; string "     ██    ██    ██    ██    ██\n"
    call $__wasi_print
    i32.const 14944  ;; string "   ██  ████  ████  ████  ████  ██\n"
    call $__wasi_print
    i32.const 15022  ;; string " ██                              ██\n"
    call $__wasi_print
    i32.const 15070  ;; string "\n🌈 Gradient Blocks:\n"
    call $__wasi_print
    i32.const 15097  ;; string "█████ ▓▓▓▓▓ ▒▒▒▒▒ ░░░░░      \n"
    call $__wasi_print
    i32.const 15171  ;; string "\n═══════════════════════════════════════════════════════════\n"
    call $__wasi_print
    i32.const 15354  ;; string "⚡ This is 100% CLARA - Dynamic loops creating patterns!\n"
    call $__wasi_print
    i32.const 15416  ;; string "🚀 Running in WebAssembly\n"
    call $__wasi_print
    i32.const 15448  ;; string "═══════════════════════════════════════════════════════════\n\n"
    call $__wasi_print
  )
)