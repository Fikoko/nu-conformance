# id: pipelines.in.collects-when-used-twice
# rule: pipelines.in.collect
# expect: output
# ---
# list<int> 3
# ---
1..3 | each {||} | do { ($in | describe) + " " + ($in | length | into string) }
