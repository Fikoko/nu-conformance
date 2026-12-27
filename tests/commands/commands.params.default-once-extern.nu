# id: commands.params.default-once-extern
# rule: commands.params.default-once
# expect: parse-error
# error: nu::parser::error
extern nu-conformance-e [a = 1 = 2]
