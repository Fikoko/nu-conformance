# id: parsing.errors.defaults-closure-expression
# rule: parsing.errors.defaults
# expect: parse-error
# error: nu::parser::invalid_variable_name
do {|x = 1 + 1| $x }
