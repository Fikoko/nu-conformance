# id: parsing.errors.defaults-def-expression
# rule: parsing.errors.defaults
# expect: parse-error
# error: nu::parser::invalid_variable_name
def f [x = 1 + 1] { $x }
