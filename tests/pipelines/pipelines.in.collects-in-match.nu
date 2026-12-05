# id: pipelines.in.collects-in-match
# rule: pipelines.in.collect
# expect: output
# ---
# list<int>
# ---
1..3 | each {||} | do { match $in { _ => ($in | describe) } }
