(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)

  ;; Write "test\n" at offset 100
  (data (i32.const 100) "test\n")

  (func $main (export "_start")
    ;; Set up iovec at offset 0
    ;; [0-3]: buffer pointer
    i32.const 0
    i32.const 100
    i32.store

    ;; [4-7]: buffer length
    i32.const 4
    i32.const 5
    i32.store

    ;; Call fd_write(stdout=1, iov=0, count=1, written=8)
    i32.const 1
    i32.const 0
    i32.const 1
    i32.const 8
    call $fd_write
    drop
  )
)
