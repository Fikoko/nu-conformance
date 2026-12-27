# id: parsing.lenient.trailing-pipe-comment
# rule: parsing.lenient.trailing-pipe
# expect: parse-error
# error: nu::parser::unexpected_eof
# status: pending
[1 2 3] | length |
# a comment
