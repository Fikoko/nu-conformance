# id: operators.member.range-stepped
# rule: operators.member.range
# expect: runtime-error
# error: nu::shell::range_with_step
2 in 1..3..5
