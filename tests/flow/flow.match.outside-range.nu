# id: flow.match.outside-range
# rule: flow.match.range-values
# expect: output
# ---
# out
# ---
match 5 { 1..3 => 'in', _ => 'out' }
