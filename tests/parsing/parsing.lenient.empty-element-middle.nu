# id: parsing.lenient.empty-element-middle
# rule: parsing.lenient.empty-element
# expect: parse-error
# error: nu::parser::parse_mismatch
# status: pending
[1 2 3] | | length
