# id: flow.match.float-in-exclusive-range
# rule: flow.match.range-values
# expect: output
# ---
# in
# ---
# status: pending
match 2.5 { 1..<3 => 'in', _ => 'out' }
