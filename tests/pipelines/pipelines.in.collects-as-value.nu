# id: pipelines.in.collects-as-value
# rule: pipelines.in.collect
# expect: output
# ---
# list<int>
# ---
1..3 | each {||} | do { let x = $in; $x | describe }
