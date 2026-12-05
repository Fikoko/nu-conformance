# id: pipelines.in.collects-stream
# rule: pipelines.in.collect
# expect: output
# ---
# list<int> (stream)
# ---
# status: pending
1..3 | each {||} | $in | describe
