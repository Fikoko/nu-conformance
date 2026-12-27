# id: declarations.names.plus
# rule: declarations.names.characters
# expect: parse-error
# error: nu::parser::invalid_variable_name
let x+y = 1
