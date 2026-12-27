# id: strings.interp.unmatched-close-double
# rule: strings.interp.unmatched-close
# expect: parse-error
# error: nu::parser::error
# status: pending
$"a)" | to nuon
