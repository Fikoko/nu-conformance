# id: flow.if.else-on-next-line
# rule: flow.if.else
# expect: parse-error
# error: nu::parser::else_on_new_line
if true { 1 }
else { 2 }
