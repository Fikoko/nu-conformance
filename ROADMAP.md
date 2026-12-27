# Roadmap

Work is split into phases. Each phase ends with something concrete to show the Nushell maintainers, so the plan can change based on their feedback. Later phases are kept vague on purpose.

## Phase 0: Foundations

Settle the format and build the tools before writing many tests.

- [x] Review how the Rust Reference handles rule identifiers and links to tests
- [x] Settle the rule ID format ([D6](design-decisions.md#d6-rule-ids))
- [x] Settle the test format ([D4](design-decisions.md#d4-test-format))
- [x] Write `run.nu`: reads `NU_BIN`, runs each test in isolation, reports pass / fail / pending
- [x] Add `NU_VERSION` with the pinned release
- [x] Set up CI on Linux, macOS and Windows against the pinned release
- [x] Write the coverage check (`check.nu`): rules without tests, tests pointing to missing rules
- [x] Confirm CI passes on all three platforms
- [ ] Decide how to give tests a minimal fixed environment ([D10](design-decisions.md#d10-isolated-test-runs))

## Phase 1: Pilot with the Strings chapter

Prove the approach on one chapter of the lang guide.

- [x] Turn every string-literal example in the lang guide's Strings chapter, and the Book page it points to, into a test
- [x] Add edge cases: escapes, interpolation, raw strings, backtick strings, bare words, unterminated strings
- [x] Draft the rule text in `rules/strings.md`
- [x] Record unclear or inconsistent behavior in `open-questions.md`
- [ ] Send small fixes upstream where the guide or the Book is inaccurate
- [ ] Check CI passes on all three platforms with the new tests

**Milestone:** post the repo in [nushell/nushell#19206](https://github.com/nushell/nushell/issues/19206) and ask whether the rule format would work inside the lang guide.

## Phase 2: Core language

Same process as the pilot, chapter by chapter, in roughly this order:

1. Basic types and literals
   - [x] Integers, floats, booleans, null
   - [x] Durations, filesizes, dates, ranges, binary
   - [x] Lists, records, tables
2. Operators
   - [x] Arithmetic, comparison, bitwise, boolean, precedence
   - [x] String, membership and regex operators, assignment, spread
3. Declarations and variable scope
   - [x] `let`, `mut`, `const`, `unlet`, names, blocks, closures, custom commands, environment
4. Flow control
   - [x] `if`/`else`, `for`, `while`, `loop`, `break`, `continue`
   - [x] `match`, `try`/`catch`/`finally`, `return`
5. Custom commands
   - [x] Defining and calling, names, shadowing, parameters, flags, rest, closures
   - [x] Input/output types, `def --wrapped`, documentation, attributes, `def --env`
6. Pipelines and `$in`
   - [x] `$in`, statements, external commands, redirection

## Phase 3: Connecting with Nushell

- [x] Run the suite against `nu --experimental-options winnow-parser`, next to the default parser. Any difference is a bug in one of them. `compare.nu` does this, and the [winnow workflow](.github/workflows/winnow.yml) runs it daily against the branch from [nushell/nushell#19140](https://github.com/nushell/nushell/pull/19140).
  - First run (branch at `7e6f622`, 1 Nov 2026): winnow parsed all 1,050 test files itself (2,826 statements, none handed to the classic parser), and every test gave the same result with both parsers. The branch's `frontends compare` found one difference in the syntax trees, in a file with a parse error.
- [x] Add tests wherever winnow and the default parser could disagree but the suite has no test yet. fdncred listed the likely areas in [#19140](https://github.com/nushell/nushell/pull/19140):
  - [x] Error recovery, odd input and errors the classic parser reads past ([Source Text and Parse Errors](rules/parsing.md))
  - [x] Alias targets ([Aliases](rules/aliases.md))
  - [x] Redirections in odd places ([Pipelines](rules/pipelines.md#redirection))
  - [x] Statements that change which commands exist mid-block: `use`, `overlay`, `hide`, `source`, `run` ([Modules and Overlays](rules/modules.md), [Scripts](rules/scripts.md))
  - [x] Long blocks, where winnow parses ahead on a second thread ([Source Text and Parse Errors](rules/parsing.md#long-blocks))
  - Second run (branch at `7e6f622`, 2 Nov 2026), with these 348 new tests: still no differences in results. `frontends compare` found one new difference in the syntax trees, for a redirection after `|`.
  - Third run (branch at `567ddc8`, 5 Nov 2026), with 32 tests for forms fdncred's mutation testing found: 4 differences in results. Winnow rejects invalid UTF-8 in a comment, which fdncred says is deliberate (question pending), and reports a spread in `use` as `export_not_found` where the classic parser ignores it (U1).
- [x] Bump to 0.117.0 (released 9 Nov 2026): the 83 pending tests for #19271 and #19415 became active, and the rules describe the new behavior.
- [x] Bump to 0.118.0 (released 19 Dec 2026): the 41 pending tests for #19126, #19486, #19598, #19626, #19643, #19676, #19734 and #19834 became active. Ten tests were updated for changes that landed just before the release without being tracked: new error names in #19916 and #19934, and `else` on a new line becoming a parse error in #19919.
- Move rule text into the lang guide through pull requests, if the maintainers agree.
- Propose running the suite in Nushell's own CI once it is stable.

## Phase 4: Harder areas

Platform-dependent behavior, left until the foundations are solid:

- Runtime errors and how they propagate
- External commands and argument passing, especially on Windows
- Environment variables and their scope
- A catalog of implementation-defined and platform-specific behavior

## Phase 5: Stable core and 1.0

Only together with the core team:

- Which commands form a stable core set (see [nushell/nushell#12768](https://github.com/nushell/nushell/issues/12768))
- How the suite supports the 1.0 promise that scripts keep working

## Ongoing

- **New releases:** bump `NU_VERSION`, rerun, and record what changed.
- **Coverage:** keep the rules-without-tests list short.
- **Scope:** finish chapters fully before starting new ones.
