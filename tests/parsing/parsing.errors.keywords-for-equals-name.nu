# id: parsing.errors.keywords-for-equals-name
# rule: parsing.errors.keywords
# expect: parse-error
# error: nu::parser::invalid_variable_name
for = [1] {}
