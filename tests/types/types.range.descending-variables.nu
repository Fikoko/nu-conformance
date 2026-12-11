# id: types.range.descending-variables
# rule: types.range.step
# expect: output
# ---
# []
# ---
# status: pending
let a = 5
let b = 1
$a..$b | each {||} | to nuon
