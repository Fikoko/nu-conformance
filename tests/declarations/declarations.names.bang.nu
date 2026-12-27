# id: declarations.names.bang
# rule: declarations.names.characters
# expect: parse-error
# error: nu::parser::invalid_variable_name
let a!b = 1
