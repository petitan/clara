(module
  (func $calculate_area (export "calculate_area") (param $width f64) (param $height f64) (result f64)
    (local $perimeter f64)
    (local $area f64)
    (local $diagonal f64)
    f64.const 2
    local.get $width
    local.get $height
    f64.add
    f64.mul
    local.set $perimeter
    local.get $width
    local.get $height
    f64.mul
    local.set $area
    f64.const 0
    local.set $diagonal
    local.get $area
  )
  (func $swap_demo (export "swap_demo") (param $x f64) (param $y f64) (result f64)
    (local $temp f64)
    (local $a f64)
    (local $b f64)
    local.get $x
    local.set $temp
    local.get $y
    local.set $a
    local.get $temp
    local.set $b
    local.get $a
    local.get $b
    f64.add
  )
)