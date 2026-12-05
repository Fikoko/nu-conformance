# id: pipelines.in.setup-before-in
# rule: pipelines.in.collect
# expect: output
# ---
# [1, 2]
# ---
def f [] { let n = 2; $in | first $n }
1..5 | each {|i| $i} | f | to nuon
