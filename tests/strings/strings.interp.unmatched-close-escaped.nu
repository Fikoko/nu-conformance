# id: strings.interp.unmatched-close-escaped
# rule: strings.interp.unmatched-close
# expect: output
# ---
# "a)"
# ---
$"a\)" | to nuon
