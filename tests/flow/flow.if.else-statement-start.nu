# id: flow.if.else-statement-start
# rule: flow.if.else
# expect: parse-error
# error: nu::parser::else_on_new_line
else { 2 }
