# id: types.range.step-down-error
# rule: types.range.bad-step
# expect: runtime-error
# error: nu::shell::range_counts_up
# status: pending
5..4..1 | each {||} | to nuon
