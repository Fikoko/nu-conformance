# id: types.range.slice-negative-end
# rule: types.range.step
# expect: output
# ---
# [b, c, d]
# ---
[a b c d] | slice 1..-1 | to nuon
