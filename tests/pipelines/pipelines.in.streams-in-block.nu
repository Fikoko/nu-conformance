# id: pipelines.in.streams-in-block
# rule: pipelines.in.collect
# expect: output
# ---
# list<int> (stream)
# ---
# status: pending
1..3 | each {||} | do { $in | describe }
