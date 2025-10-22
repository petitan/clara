(module
  (func $max (export "max") (param $a f64) (param $b f64) (result f64)
    local.get $a
    local.get $b
    f64.gt
    if (result f64)
      local.get $a
    else
      local.get $b
    end
  )
)