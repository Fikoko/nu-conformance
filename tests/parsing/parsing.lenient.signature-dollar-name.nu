# id: parsing.lenient.signature-dollar-name
# rule: parsing.lenient.signature
# expect: output
# ---
# [1, [2, 3]]
# ---
def g [$x: int, ...$r] { [$x $r] }
g 1 2 3 | to nuon
