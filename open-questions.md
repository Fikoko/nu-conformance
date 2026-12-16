# Open questions

Behavior that the tests record as it is today, but that may not be intended. Each question links to the rule that describes the current behavior. None of these are decided here; they are for the Nushell maintainers ([D2](design-decisions.md#d2-describe-current-behavior-dont-prescribe)).

If the maintainers decide to change one, the affected tests get the new expected result and `status: pending` until a release implements it.

Questions marked **Resolved** have been decided by the maintainers. Once the release with the change is the pinned version, their tests check the new behavior. All of them so far are fixed in 0.117.0. The question text below the marker still describes the old behavior.

Questions marked **Answered** describe intended behavior, as confirmed by the maintainers in [#1](https://github.com/Fikoko/nu-conformance/issues/1). Their tests stay as they are. Answers that call for documentation changes are collected under [Documentation fixes](#documentation-fixes).

The questions from S1 to C3 have all been resolved or answered, and so have A1, P1, H1 and R1, in [#19415](https://github.com/nushell/nushell/pull/19415). U1 is fixed in [#19598](https://github.com/nushell/nushell/pull/19598), for 0.118.0. New questions are added below them as they come up.

The behavior in the questions below was found in Nushell 0.116.1. The suite now targets 0.117.0.

## Strings

### S1. Adjacent quotes keep the quote characters

**Answered** by the maintainers in [#1](https://github.com/Fikoko/nu-conformance/issues/1): intended. A quoted word runs to its last quote of the same kind, and the inner quotes are kept.

Rule: [`strings.adjacent.same-quote`](rules/strings.md)

```nu
'a''b' | to nuon    # => "a''b"
"a""b" | to nuon    # => "a\"\"b"
'a'b                # => Error: nu::parser::extra_token_after_closing_delimiter
'a'"b"              # => Error: nu::parser::extra_token_after_closing_delimiter
```

Two same-kind quoted strings written together become one string that contains the quotes, while every other combination is an error. Is `'a''b'` meant to be accepted? If so, should the result be `a''b`, or should it be an error like the others?

### S2. Invalid UTF-8 from `\x` escapes gives an unclear error

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): the error is now `nu::parser::error` (invalid UTF-8 from `\x` escapes in string).

Rule: [`strings.double-quoted.escapes.hex-utf8`](rules/strings.md)

```nu
"\xFF"
# => Error: nu::parser::parse_mismatch
# =>   × Parse mismatch: expected any shape.
```

Every other bad escape gives `nu::parser::error` with a message naming the problem (for example "invalid hex escape"). This one gives a generic parse mismatch. Should it report that the bytes are not valid UTF-8, and with which code?

### S3. Unclosed raw strings use a different error code

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): the error is now `nu::parser::unclosed_delimiter`.

Rule: [`strings.raw.unclosed`](rules/strings.md)

```nu
"abc     # => nu::parser::unclosed_delimiter
'abc     # => nu::parser::unclosed_delimiter
`abc     # => nu::parser::unclosed_delimiter
$"abc    # => nu::parser::unclosed_delimiter
r#'abc   # => nu::parser::unexpected_eof
```

Should an unclosed raw string also be `unclosed_delimiter`?

### S4. Binary values in interpolation become a list of numbers

**Answered** by the maintainers in [#1](https://github.com/Fikoko/nu-conformance/issues/1): intended. Interpolation shows a value's display form, and `into string` is a strict conversion.

Rule: [`strings.interp.structured`](rules/strings.md)

```nu
$"(0x[01 ff])"          # => "[1, 255]"
0x[01 ff] | into string # => Error: nu::shell::cant_convert
```

Interpolation turns a binary value into the text of a list of byte values. `into string` refuses to convert binary at all. More generally, interpolation and `into string` disagree for lists, records and binary values. Which conversions are intended to be stable?

### S5. A backtick string after `let =` runs a command

**Answered** by the maintainers in [#1](https://github.com/Fikoko/nu-conformance/issues/1): intended. A backtick string in command position is a command, as the Book says.

Rule: [`strings.backtick.command-position`](rules/strings.md)

```nu
let x = `a b`
# => Error: nu::shell::external_command — Command `a b` not found
let x = 'a b'    # works, $x is "a b"
```

This matches the Book ("a backtick-quoted string in the first position of an expression will be interpreted as a command"), but it may surprise people who use backticks as a way to quote text with spaces. Is this intended?

## Types

### T1. Infinity compares as equal to every number

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): `inf` compares as larger than every finite number, and `[1.0 inf] | math max` is `inf`.

Rule: [`types.float.infinity-compare`](rules/types.md)

```nu
inf == 1        # => true
inf == -inf     # => true
inf > 1         # => false
1 < inf         # => false
[1.0 inf] | math max   # => 1.0
```

This looks like a bug. Under IEEE 754, `inf > 1` is `true` and `inf == 1` is `false`. `sort` already orders infinity correctly, so the comparison operators and `math max` seem to use a different code path.

### T2. There is no unary minus for expressions

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): `-$x` and `-(expr)` negate their value.

Rule: [`types.minus.literal-only`](rules/types.md)

```nu
-(2 + 3)            # => "-5" (a string)
let x = 5; -$x      # => "-$x" (a string)
0 - $x              # => -5
```

A `-` before a parenthesized expression or a variable gives a string instead of negating, and there is no error. Is a unary minus planned, or should these at least be errors?

### T3. A sign makes hex, octal and binary literals into strings

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): `-0x10` is `-16` and `+0b11` is `3`.

Rule: [`types.int.radix-sign`](rules/types.md)

```nu
-100 | describe     # => int
-0x10 | describe    # => string
+0b11               # => runs a command named `+0b11`
```

Should `-0x10` be `-16`, or a parse error?

### T4. Out-of-range integer literals become floats

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): an integer literal too large for 64 bits is a parse error. Add `.0` to write a float.

Rule: [`types.int.too-large`](rules/types.md)

```nu
9223372036854775807 | describe    # => int
9223372036854775808 | describe    # => float
9223372036854775807 + 1           # => Error: nu::shell::operator_overflow
```

A literal one past the largest integer silently becomes a float and loses precision, while arithmetic that overflows is an error. Should the literal be an error too?

### T5. Underscores are accepted almost anywhere in numbers

**Answered** by the maintainers in [#1](https://github.com/Fikoko/nu-conformance/issues/1): intended ([nushell/nushell#7759](https://github.com/nushell/nushell/issues/7759)). `_1` being an integer may be worth tightening.

Rule: [`types.int.underscores`](rules/types.md)

```nu
[1_ 1__0 _1 0x_ff] | to nuon    # => [1, 10, 1, 255]
```

Digit separators in most languages must sit between digits. Is accepting a leading, trailing or doubled underscore intended?

### T6. `inf` and `nan` ignore case, but `true` and `null` don't

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): only `inf`, `nan` and `NaN` are special floats. Other spellings, such as `INF` and `Nan`, are strings.

Rules: [`types.float.special-case`](rules/types.md), [`types.bool.literals`](rules/types.md), [`types.nothing.literal`](rules/types.md)

```nu
[INF NAN] | to nuon             # => [inf, NaN]
[True NULL] | each { describe } # => [string, string]
```

Should the float names be case-sensitive like the other keywords?

### T7. Literals just past the 64-bit limit saturate instead of failing

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): a filesize or duration literal that doesn't fit is a parse error, `nu::parser::literal_too_large`.

Rules: [`types.duration.range`](rules/types.md), [`types.filesize.range`](rules/types.md)

```nu
9223372036854775808ns | to nuon   # => 9223372036854775807ns (silently the largest value)
106752day                         # => Error: nu::compile::invalid_literal
8EiB | to nuon                    # => 9223372036854775807b (silently the largest value)
10EiB                             # => Error: nu::compile::invalid_literal
```

The limit check seems to let through values exactly at 2^63, which then saturate. This may be the same floating-point comparison issue in both places.

### T8. Invalid dates silently become strings

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): a word written like a date that isn't a valid date is a parse error.

Rule: [`types.datetime.invalid`](rules/types.md)

```nu
[2024-02-29] | describe    # => list<datetime>
[2023-02-29] | describe    # => list<string>
2023-02-29                 # => runs a command named `2023-02-29`
```

A typo in a date literal gives a string instead of an error. Should something that looks like a date but isn't valid be a parse error?

### T9. Duration units are case-sensitive, filesize units are not

**Answered** by the maintainers in [#1](https://github.com/Fikoko/nu-conformance/issues/1): intended. Filesize units ignore case on purpose, and duration units never did.

Rules: [`types.duration.units`](rules/types.md), [`types.filesize.case-insensitive`](rules/types.md)

```nu
[1KIB 1kib] | to nuon     # => [1024b, 1024b]
[1Sec 1SEC] | describe    # => list<string>
```

Should the two kinds of unit follow the same rule?

### T10. `+` works on plain numbers but not on durations or filesizes

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): `+5sec` and `+1kB` are numbers.

Rules: [`types.duration.sign`](rules/types.md), [`types.filesize.literal`](rules/types.md)

```nu
+50 | describe       # => int
[+5sec] | describe   # => list<string>
[+1kB] | describe    # => list<string>
```

This is related to T3: a sign is accepted in some literal forms and not others.

### T11. A stray `]` becomes part of a list item

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): `[1 2]]` is a parse error, `nu::parser::unbalanced_delimiter`.

Rule: [`types.list.extra-close`](rules/types.md)

```nu
[1 2]] | to nuon    # => [1, "2]"]
```

An extra closing bracket silently turns the last item into a string instead of being reported. Should this be a parse error?

### T12. Which bare words can be record keys and column names

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): `{true: 1}` and `[[1 2]; [3 4]]` parse, with the keys as strings.

Rules: [`types.record.keys`](rules/types.md), [`types.table.literal`](rules/types.md)

```nu
{1: one} | columns   # => ["1"]
{true: 1}            # => Error: nu::parser::parse_mismatch_with_full_string_msg
[[1 2]; [3 4]]       # => Error: nu::parser::error (must be a string)
```

A number works as a record key but not as a table column name, and `true` and `null` work as neither. Should these follow one rule?

### T13. Duplicate keys in a literal are found at runtime

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): a duplicate field in a record or table literal is a parse error, `nu::parser::column_defined_twice`.

Rules: [`types.record.duplicate-keys`](rules/types.md), [`types.table.duplicate-header`](rules/types.md)

```nu
print before; {a: 1, a: 2}
# => before
# => Error: nu::shell::column_defined_twice
```

The duplicate is visible in the source, but the error only comes when the record is evaluated, after earlier code has run. Should duplicate literal keys be a parse error?

### T14. A table literal can't have zero rows

**Answered** by the maintainers in [#1](https://github.com/Fikoko/nu-conformance/issues/1): intended. An empty table is `[]`, since lists carry no schema at runtime.

Rule: [`types.table.literal`](rules/types.md)

```nu
[[a b];]    # => Error: nu::parser::parse_mismatch (expected table row)
```

There is no literal for an empty table with named columns. Is that intended?

## Operators

### O1. `not` binds tighter than documented

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): `not` has the precedence `help operators` lists, so `not $a == $b` means `not ($a == $b)`.

Rule: [`operators.not.operand`](rules/operators.md)

```nu
not ("a" == "b")    # => true
not "a" == "b"      # => Error: nu::shell::cant_convert (can't convert string to boolean)
let x = 1; not $x == 2   # => same error
```

The lang guide, the Book and `help operators` all list `not` (precedence 55) below the comparison operators (80), so `not "a" == "b"` should mean `not ("a" == "b")`. The parser applies `not` to the next value only. Should the parser change, or the documentation?

### O2. Ordering against `null` gives `null`

**Answered** by the maintainers in [#1](https://github.com/Fikoko/nu-conformance/issues/1): intended ([nushell/nushell#8617](https://github.com/nushell/nushell/issues/8617)). An ordering comparison with `null` gives `null`.

Rule: [`operators.compare.null`](rules/operators.md)

```nu
null < 1 | describe    # => nothing
let x = null; if $x < 5 { "small" }   # => Error: nu::shell::cant_convert
null == 1              # => false
```

`==` and `!=` with `null` give a boolean, but `<`, `<=`, `>` and `>=` give `null`, and the error only appears where the result is used. Should these give `false`, or an error at the comparison?

### O3. The smallest integer `mod -1` overflows

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): `(-9223372036854775808) mod -1` is `0`.

Rule: [`operators.arith.overflow`](rules/operators.md)

```nu
(-9223372036854775808) mod -1   # => Error: nu::shell::operator_overflow
```

The result is `0`, which fits in 64 bits. The error comes from the underlying integer remainder check. Is it intended?

### O4. `in` is stricter about number types than `==`

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): `1 in [1.0]` is `true`.

Rule: [`operators.member.types`](rules/operators.md)

```nu
1 == 1.0          # => true
[1] == [1.0]      # => true
1 in [1.0]        # => Error: nu::parser::operator_incompatible_types
```

Integers and floats compare equal everywhere else. Should `in` accept an integer in a list of floats (and the reverse)?

## Declarations and scope

### D1. `unlet` on a constant does nothing

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271), revised in commit `27f09f9`: `unlet` on a constant hides its name, so using it afterwards is a parse error, `nu::parser::variable_not_found`.

Rule: [`declarations.unlet.const`](rules/declarations.md)

```nu
const x = 1; unlet $x; $x    # => 1
let y = 1; unlet $y; $y      # => Error: nu::shell::variable_not_found
```

There is no error, and the constant is still there. Should `unlet` delete constants, or reject them?

### D2. `unlet $in` is accepted

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): `unlet $in` is a compile error, `nu::compile::invalid_literal`.

Rule: [`declarations.unlet.builtins`](rules/declarations.md)

```nu
unlet $nu    # => Error: nu::compile::invalid_literal
unlet $in    # => no error
```

The lang guide says `$in` is a built-in variable that can't be deleted.

### D3. `where` can use `mut` variables, unlike other closures

**Answered** by the maintainers in [#1](https://github.com/Fikoko/nu-conformance/issues/1): reading a `mut` variable in `where` is intended. The lang guide should say so.

**Partly resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): assigning to a `mut` variable inside a `where` condition is a parse error, since the assignment never took effect. Reading one, as below, still works, so the question stays open.

Rule: [`scope.closure.where`](rules/scope.md)

```nu
mut x = 1
[1 2] | where {|v| $v > $x }   # => [2]
[1 2] | each {|v| $v > $x }    # => Error: nu::parser::expected_keyword (capture of mutable variable)
```

The lang guide lists `where` among the commands whose closures can't capture `mut` variables. Is `where` meant to be an exception?

### D4. List item types in annotations are checked only at runtime

**Answered** by the maintainers in [#1](https://github.com/Fikoko/nu-conformance/issues/1): intended. Element types in annotations are checked at runtime, as part of gradual typing.

Rule: [`declarations.let.annotation-items`](rules/declarations.md)

```nu
let x: int = "ten"            # => Error: nu::parser::type_mismatch
let x: list<int> = [1 "a"]    # => Error: nu::shell::type_mismatch (at runtime)
```

The item types of the literal are known while parsing. Should this be a parse error too?

## Flow control

### F1. `for` over a record runs once with the whole record

**Answered** by the maintainers in [#1](https://github.com/Fikoko/nu-conformance/issues/1): intended. `for` iterates like `each`, and a record is one value. The docs should say so.

Rule: [`flow.for.single-value`](rules/flow.md)

```nu
for x in {a: 1, b: 2} { print ($x | to nuon) }   # => {a: 1, b: 2} (one iteration)
for x in 5 { print $x }                           # => 5 (one iteration)
for x in null { print $x }                        # => (no iterations)
```

Anything that isn't a list, range or table is iterated as a single item, and `null` as no items. Is that intended, or should a record iterate over its key-value pairs, and other values be an error?

### F2. `for` can't start a pipeline, but `while` and `loop` can

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): `while` and `loop` can't be piped, like `for`.

Rule: [`flow.for.statement`](rules/flow.md)

```nu
while false { } | describe      # => nothing
loop { break } | describe       # => nothing
for x in [1] { } | describe     # => Error: nu::parser::unexpected_keyword
```

All three are statements that produce `null`. Should they follow the same rule?

### F3. A non-boolean condition gives different errors in `if` and `while`

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): `if 1 { }` gives `nu::shell::type_mismatch`, the same as `while`.

Rules: [`flow.if.condition`](rules/flow.md), [`flow.while.condition`](rules/flow.md)

```nu
if 1 { }       # => Error: nu::shell::cant_convert
while 1 { }    # => Error: nu::shell::type_mismatch
```

The same mistake gives two different error codes. Should they be the same?

### F4. A float inside an integer range doesn't match a range pattern

**Answered** by the maintainers in [#1](https://github.com/Fikoko/nu-conformance/issues/1): range membership means "a value the range produces", so `1.5` doesn't match `1..2`. The lang guide's wording should change.

**Related fix in 0.117.0** in [#19271](https://github.com/nushell/nushell/pull/19271): a float range includes its end value correctly, so `2.0 in 1.0..2.0` is `true`. The range pattern below still doesn't match `1.5`, so the question stays open.

Rule: [`flow.match.range-values`](rules/flow.md)

```nu
match 1.5 { 1..2 => 'in', _ => 'out' }   # => out
1.5 in 1..2                              # => false
```

The lang guide says a range pattern matches "a number inside the range". Should `1.5` match `1..2`, or should the guide say the pattern matches only the values the range produces?

### F5. `match` compares by type, except for integers and floats

**Answered** by the maintainers in [#1](https://github.com/Fikoko/nu-conformance/issues/1): intended. `match` compares with `==`, so `1` and `1.0` match. The lang guide should mention it.

Rule: [`flow.match.literals`](rules/flow.md)

```nu
match "3" { 3 => 'int', "3" => 'string' }    # => string
match 1.0 { 1 => 'int one', _ => 'other' }    # => int one
```

The lang guide says values are compared "by type as well as value". Integers and floats match each other by value, as with `==`. Should the guide mention this exception?

### F6. `match` and `in` disagree about ranges

**Answered** by fdncred on the Nushell Discord (5 Dec 2026): probably intended, since comparing floats to integers isn't easy.

**Resolved in 0.118.0** by [#19734](https://github.com/nushell/nushell/pull/19734): `in` now treats a range as the interval between its ends too, so `match` and `in` agree again.

Rules: [`flow.match.range-values`](rules/flow.md), [`operators.member.range`](rules/operators.md)

```nu
match 1.5 { 1..2 => 'in', _ => 'out' }   # => in   (from 0.118.0, #19643)
1.5 in 1..2                              # => false
```

F4 settled that range membership means "a value the range produces", and both used that rule in 0.117.0. [#19643](https://github.com/nushell/nushell/pull/19643) changed range patterns to test the interval between the ends, also for stepped ranges such as `1..2..3`, but `in` still tests the values the range produces. Is the difference intended, or should `in` change too?

## Custom commands

### C1. A parameter after `...rest` takes the first argument

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): a parameter after the rest parameter is a parse error, `nu::parser::positional_after_rest`.

Rule: [`commands.params.after-rest`](rules/commands.md)

```nu
def f [...r, a] { {r: $r, a: $a} }
f 1 2 3    # => {r: [2, 3], a: 1}
```

The signature reads as if `a` were the last argument, but it receives the first. Should a parameter after the rest parameter be a parse error?

### C2. Duplicate parameters and short flags are accepted

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): repeated parameter, flag and short-flag names, and a `--help` flag, are parse errors.

Rule: [`commands.params.duplicates`](rules/commands.md)

```nu
def f [a, a] { $a }; f 1 2                            # => 2
def f [--x (-x), --y (-x)] { [$x $y] }; f -x          # => [true, false]
def f [--help] { 'mine' }; f --help                   # => shows the built-in help
```

These look like mistakes in the signature, but none is reported. Should they be parse errors?

### C3. `@deprecated --report every` warns only once in a script

**Resolved in 0.117.0** by [#19271](https://github.com/nushell/nushell/pull/19271): a script shows every deprecation warning.

Rule: [`commands.attr.deprecated-report`](rules/commands.md)

```nu
@deprecated --report every
def g [] { 1 }
g; g; g    # => one nu::parser::deprecated warning
```

The Book and `help "attr deprecated"` say `--report every` warns on every call. In a script there is one warning, the same as the default. Does `every` only apply across separate REPL entries?

## Aliases

### A1. A pipe in an alias becomes an argument

**Resolved in 0.117.0** by [#19415](https://github.com/nushell/nushell/pull/19415): a `|` or a redirection in an alias expansion is a parse error, `nu::parser::cant_alias_expression`.

Rule: [`aliases.expansion.pipe`](rules/aliases.md)

```nu
alias q = echo 1 | str length
q | to nuon    # => [1, "|", str, length]
```

The Book says an alias with a pipe "won't work". It is accepted, and the `|` and the words after it are passed to the command as arguments, with no error. Should a `|` in an alias expansion be a parse error?

## Source text

### P1. A byte-order mark at the start of a script isn't skipped

**Resolved in 0.117.0** by [#19415](https://github.com/nushell/nushell/pull/19415): a byte-order mark at the start of a script, a module file or a config file is skipped.

Rule: [`parsing.source.bom`](rules/parsing.md)

```nu
# a file containing EF BB BF, then: 1 + 1
# => Error: nu::shell::external_command
```

The byte-order mark becomes part of the first word. Some editors on Windows add one when saving a file as UTF-8, and the script then fails with a confusing error. Should `nu` skip a byte-order mark at the start of a file?

## Modules

### H1. `hide` in a nested block also hides the name outside it

**Resolved in 0.117.0** by [#19415](https://github.com/nushell/nushell/pull/19415): `hide` inside a block hides the name only in that block.

Rule: [`modules.hide.scope`](rules/modules.md)

```nu
def f [] { 1 }
def g [] { hide f }    # g is never called
f                      # => Error: nu::shell::external_command
```

`help hide` says it hides definitions "in the current scope". A `hide` inside `do { }`, `if` or the body of a command that never runs also hides the name in the enclosing block. Should `hide` only affect the block it is written in, like `def`, `alias` and `use`?

### U1. A spread in `use` imports nothing

**Resolved in 0.118.0** by [#19598](https://github.com/nushell/nushell/pull/19598), closing [#19514](https://github.com/nushell/nushell/issues/19514): a spread after the module name in `use` or `export use` is a parse error, `nu::parser::wrong_import_pattern`, the same error as a spread inside a member list.

Rule: [`modules.use.spread`](rules/modules.md)

```nu
module m { export def f [] { 'f' }; export def g [] { 'g' } }
const names = [f g]
use m ...$names
f              # => Error: nu::shell::external_command
```

A spread after the module name is accepted, but nothing is imported, with no error, whether the list is a `let` or a `const`. The winnow parser reports `nu::parser::export_not_found` here instead, so the two parsers disagree. Should a `const` list spread into `use` import those names, or should a spread there be an error?

## Scripts

### R1. Commands from a script run with `run` leak into the caller

**Resolved in 0.117.0** by [#19415](https://github.com/nushell/nushell/pull/19415): the script's commands, including `main`, stay inside it.

Rule: [`scripts.run.definitions`](rules/scripts.md)

```nu
# h.nu:  def helper [] { 'h' }; 'ran'
run h.nu | ignore
helper             # => h

# d.nu:  def main [x: int] { $x * 2 }
run d.nu 21        # in a script: prints 42, then Error: nu::parser::missing_positional
```

The Book says the script "runs in its own scope", and its variables and environment changes do stay inside it. Its commands don't: they are still defined after `run`, including `main`. In a script, `nu` then calls that `main` again when the script ends, without arguments, which fails if `main` has required parameters. Should the commands stay inside the script, as its variables do?

## Documentation fixes

Places where `nu` is right and the documentation is wrong, incomplete or unclear. Each could be a small pull request to [nushell.github.io](https://github.com/nushell/nushell.github.io).

- **Lang guide, Variables:** `where` is listed among the commands whose closures can't capture `mut` variables, but reading one is allowed (D3).
- **Lang guide, `match`:** a range pattern matches a value the range produces, not any number inside the range (F4). Values are compared with `==`, so `1` and `1.0` match (F5).
- **Lang guide and Book, `for`:** say that a record, and any value that isn't a list, range or table, is iterated as a single item (F1).
- **Book:** the example `[Infinity -Infinity]` gives strings from 0.117.0 on. Use `inf` and `-inf`.
- **Book:** the list of string escapes is missing `\ ` (an escaped space).
- **Book:** the table on escaping `)` in string interpolation doesn't match current behavior.
- **Book:** the octal example `0o[1234567]` is not a valid binary literal.
- **Lang guide, Strings:** the backtick string section is still in note form.
- **Lang guide, Pipelines:** the "Best practices" heading has no content.
- **Book, Aliases:** `help hi` prints ``Alias for `greet` ``, with backticks around the command name.
- **Book, Aliases:** "Piping in Aliases" says an alias with a pipe won't work. It would help to say what happens instead: the pipe is passed as an argument (A1).
- **Lang guide, Ranges:** from 0.118.0 ([#19734](https://github.com/nushell/nushell/pull/19734)), ranges only count up, so the descending examples such as `5..1` produce nothing. Use `1..5 | reverse` instead.
- **Lang guide, Durations:** from 0.118.0 ([#19834](https://github.com/nushell/nushell/pull/19834)), `-34.65day | into string` gives `-4wk -6day -15hr -36min`, with a sign on every unit. The guide shows `-4wk 6day 15hr 36min`, which is still what string interpolation and tables show.
