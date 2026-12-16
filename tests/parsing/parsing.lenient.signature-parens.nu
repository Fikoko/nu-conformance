# id: parsing.lenient.signature-parens
# rule: parsing.lenient.signature
# expect: output
# ---
# [3, true]
# ---
def f (x: int, --y) { [$x $y] }
f 3 --y | to nuon
