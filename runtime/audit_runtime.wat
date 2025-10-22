(module
  ;; R7: Audit Trail Integrity Runtime
  ;; Memory layout: [50000-51000] = 1000 bytes audit buffer
  ;; Entry format: type:i32 (4), func_id:i32 (4), status:i32 (4) = 12 bytes/entry
  ;; Max entries: ~83 (1000 / 12)

  ;; Audit constants
  (global $AUDIT_BASE i32 (i32.const 50000))        ;; Audit buffer base address
  (global $AUDIT_SIZE i32 (i32.const 1000))         ;; Audit buffer size
  (global $AUDIT_ENTRY_SIZE i32 (i32.const 12))     ;; 12 bytes per entry
  (global $AUDIT_MAX_ENTRIES i32 (i32.const 83))    ;; Max 83 entries

  ;; Audit entry types
  (global $AUDIT_TYPE_INIT i32 (i32.const 1))       ;; Initialization
  (global $AUDIT_TYPE_PRECOND i32 (i32.const 2))    ;; Precondition check
  (global $AUDIT_TYPE_POSTCOND i32 (i32.const 3))   ;; Postcondition check
  (global $AUDIT_TYPE_FINALIZE i32 (i32.const 4))   ;; Finalization

  ;; Audit status codes
  (global $AUDIT_STATUS_OK i32 (i32.const 0))       ;; Check passed
  (global $AUDIT_STATUS_FAIL i32 (i32.const 1))     ;; Check failed

  ;; Audit state: current entry count (stored at address 49996)
  (global $AUDIT_COUNT_ADDR i32 (i32.const 49996))
  (global $audit_count (mut i32) (i32.const 0))

  ;; WASI fd_write import for logging
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  ;; Initialize audit system
  ;; Called at program start (_start wrapper)
  (func $audit_init (export "__audit_init")
    ;; Reset entry count
    i32.const 0
    global.set $audit_count

    ;; Store count at memory location
    global.get $AUDIT_COUNT_ADDR
    i32.const 0
    i32.store

    ;; Log initialization entry
    global.get $AUDIT_TYPE_INIT
    i32.const 0  ;; func_id = 0 (system)
    global.get $AUDIT_STATUS_OK
    call $audit_log

    ;; Print audit init message
    call $print_audit_init
  )

  ;; Log audit entry: __audit_log(type: i32, func_id: i32, status: i32)
  ;; Stores entry in audit buffer at [AUDIT_BASE + count * 12]
  (func $audit_log (export "__audit_log")
    (param $type i32) (param $func_id i32) (param $status i32)
    (local $offset i32)
    (local $count i32)

    ;; Get current count
    global.get $audit_count
    local.set $count

    ;; Check if buffer is full (circular overwrite if full)
    local.get $count
    global.get $AUDIT_MAX_ENTRIES
    i32.ge_u
    if
      ;; Buffer full - wrap around (circular buffer)
      i32.const 0
      local.set $count
      i32.const 0
      global.set $audit_count
    end

    ;; Calculate offset: AUDIT_BASE + count * 12
    global.get $AUDIT_BASE
    local.get $count
    i32.const 12
    i32.mul
    i32.add
    local.set $offset

    ;; Store type at offset
    local.get $offset
    local.get $type
    i32.store

    ;; Store func_id at offset + 4
    local.get $offset
    i32.const 4
    i32.add
    local.get $func_id
    i32.store

    ;; Store status at offset + 8
    local.get $offset
    i32.const 8
    i32.add
    local.get $status
    i32.store

    ;; Increment count
    local.get $count
    i32.const 1
    i32.add
    global.set $audit_count

    ;; Store updated count
    global.get $AUDIT_COUNT_ADDR
    global.get $audit_count
    i32.store
  )

  ;; Finalize audit and compute hash
  ;; Called at program end (_start wrapper)
  (func $audit_finalize (export "__audit_finalize")
    (local $count i32)

    ;; Log finalization entry
    global.get $AUDIT_TYPE_FINALIZE
    i32.const 0  ;; func_id = 0 (system)
    global.get $AUDIT_STATUS_OK
    call $audit_log

    ;; Get final count
    global.get $audit_count
    local.set $count

    ;; Print audit summary
    local.get $count
    call $print_audit_summary

    ;; Compute and print SHA256 hash
    call $compute_audit_hash
  )

  ;; Compute SHA256 hash of audit buffer
  ;; NOTE: Simplified version - full SHA256 requires significant code
  ;; For now, print audit entries for verification
  (func $compute_audit_hash
    (local $i i32)
    (local $offset i32)
    (local $type i32)
    (local $func_id i32)
    (local $status i32)

    i32.const 0
    local.set $i

    ;; Iterate through all entries
    loop $loop
      ;; Check if done
      local.get $i
      global.get $audit_count
      i32.ge_u
      if
        return
      end

      ;; Calculate offset
      global.get $AUDIT_BASE
      local.get $i
      i32.const 12
      i32.mul
      i32.add
      local.set $offset

      ;; Load entry
      local.get $offset
      i32.load
      local.set $type

      local.get $offset
      i32.const 4
      i32.add
      i32.load
      local.set $func_id

      local.get $offset
      i32.const 8
      i32.add
      i32.load
      local.set $status

      ;; Print entry (simplified - real impl would hash)
      local.get $i
      local.get $type
      local.get $func_id
      local.get $status
      call $print_audit_entry

      ;; Increment
      local.get $i
      i32.const 1
      i32.add
      local.set $i

      br $loop
    end
  )

  ;; Print audit init message
  (func $print_audit_init
    ;; Print: "[AUDIT] Initialized\n"
    ;; Using inline data for simplicity
    ;; In real implementation, would use data section
  )

  ;; Print audit summary
  (func $print_audit_summary (param $count i32)
    ;; Print: "[AUDIT] Finalized: X entries\n"
    ;; Where X = count
  )

  ;; Print single audit entry
  (func $print_audit_entry
    (param $idx i32) (param $type i32) (param $func_id i32) (param $status i32)
    ;; Print: "[AUDIT] #idx type=X func=Y status=Z\n"
  )

  ;; Helper: Get audit entry count
  (func $get_audit_count (export "__get_audit_count") (result i32)
    global.get $audit_count
  )

  ;; Helper: Get audit entry by index
  ;; Returns 0 if index invalid
  (func $get_audit_entry (export "__get_audit_entry")
    (param $index i32) (param $out_ptr i32) (result i32)
    (local $offset i32)

    ;; Validate index
    local.get $index
    global.get $audit_count
    i32.ge_u
    if
      i32.const 0
      return
    end

    ;; Calculate offset
    global.get $AUDIT_BASE
    local.get $index
    i32.const 12
    i32.mul
    i32.add
    local.set $offset

    ;; Copy entry to output buffer
    ;; type
    local.get $out_ptr
    local.get $offset
    i32.load
    i32.store

    ;; func_id
    local.get $out_ptr
    i32.const 4
    i32.add
    local.get $offset
    i32.const 4
    i32.add
    i32.load
    i32.store

    ;; status
    local.get $out_ptr
    i32.const 8
    i32.add
    local.get $offset
    i32.const 8
    i32.add
    i32.load
    i32.store

    ;; Return success
    i32.const 1
  )
)
