# id: types.range.append
# rule: types.range.literal
# expect: output
# ---
# [1, 2, 3, 4]
# ---
# status: pending
(1..3) ++ [4] | to nuon
