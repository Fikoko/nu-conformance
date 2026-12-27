# id: declarations.names.pipe
# rule: declarations.names.characters
# expect: parse-error
# error: nu::parser::assignment_requires_variable
let a|b = 1
