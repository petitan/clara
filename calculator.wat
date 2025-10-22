(module
  (func $square (export "square") (param $x f64) (result f64)
    local.get $x
    local.get $x
    f64.mul
  )
  (func $average (export "average") (param $a f64) (param $b f64) (result f64)
    (local $sum f64)
    local.get $a
    local.get $b
    f64.add
    local.set $sum
    local.get $sum
    f64.const 2
    f64.div
  )
  (func $pythagoras (export "pythagoras") (param $a f64) (param $b f64) (result f64)
    (local $a_squared f64)
    (local $b_squared f64)
    (local $sum f64)
    local.get $a
    call $square
    local.set $a_squared
    local.get $b
    call $square
    local.set $b_squared
    local.get $a_squared
    local.get $b_squared
    f64.add
    local.set $sum
    local.get $sum
  )
)