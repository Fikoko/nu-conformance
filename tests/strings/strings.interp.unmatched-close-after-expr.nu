# id: strings.interp.unmatched-close-after-expr
# rule: strings.interp.unmatched-close
# expect: parse-error
# error: nu::parser::error
# status: pending
$"(1 + 1))" | to nuon
