# id: types.range.spread
# rule: types.range.literal
# expect: output
# ---
# [0, 1, 2, 3]
# ---
# status: pending
[0 ...(1..3)] | to nuon
