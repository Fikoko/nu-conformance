# id: parsing.lenient.signature-dollar-closure
# rule: parsing.lenient.signature
# expect: output
# ---
# 5
# ---
do {|$x| $x } 5 | to nuon
