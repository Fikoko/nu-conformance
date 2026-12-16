# id: types.duration.display-negative-round-trip
# rule: types.duration.display
# expect: output
# ---
# true
# ---
# status: pending
(-119sec | into string | into duration) == -119sec
