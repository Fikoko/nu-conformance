# id: flow.match.float-in-stepped-range
# rule: flow.match.range-values
# expect: output
# ---
# in
# ---
# status: pending
match 1.5 { 1..2..3 => 'in', _ => 'out' }
