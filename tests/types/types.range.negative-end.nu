# id: types.range.negative-end
# rule: types.range.step
# expect: output
# ---
# []
# ---
1..-1 | each {||} | to nuon
