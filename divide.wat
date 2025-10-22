(module
  (func $divide (export "divide") (param $a f64) (param $b f64) (result f64)
    local.get $a
    local.get $b
    f64.div
  )
  (func $add (export "add") (param $x f64) (param $y f64) (result f64)
    local.get $x
    local.get $y
    f64.add
  )
  (func $multiply (export "multiply") (param $a f64) (param $b f64) (result f64)
    local.get $a
    local.get $b
    f64.mul
  )
  (func $calculate (export "calculate") (param $x f64) (param $y f64) (result f64)
    (local $sum f64)
    (local $product f64)
    local.get $x
    local.get $y
    call $add
    local.set $sum
    local.get $sum
    f64.const 2
    call $multiply
    local.set $product
    local.get $product
  )
)