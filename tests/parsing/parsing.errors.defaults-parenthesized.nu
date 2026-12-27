# id: parsing.errors.defaults-parenthesized
# rule: parsing.errors.defaults
# expect: output
# ---
# 2
# ---
def f [x = (1 + 1)] { $x }
f | to nuon
