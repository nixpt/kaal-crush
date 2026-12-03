# kaal.crush

The pure-Crush core of the [kaal](https://github.com/nixpt/kaal) Rust crate:
civil dates, spans, RFC 3339 instants, intervals, timelines and schedules.
No capabilities, so nothing to grant; it runs in `crush` and in the browser
alike.

```crush
import kaal { date_parse, date_add_months, date_to_string, date_iso_week,
              ts_parse_rfc3339, ts_to_rfc3339, ts_add_days,
              interval_new, timeline_from, timeline_insert, timeline_duration,
              schedule_every, schedule_occurrences, span_days }

fn main() {
    let parsed = date_parse("2024-01-31")
    if parsed.ok {
        // Month arithmetic clamps to the target month.
        io.print(date_to_string(date_add_months(parsed.value, 1)))  // 2024-02-29
        let week = date_iso_week(parsed.value)
        io.print(week.year, "-W", week.week, "-", week.day)         // 2024-W5-3
    }

    let instant = ts_parse_rfc3339("2023-11-14T22:13:20Z").value
    io.print(ts_to_rfc3339(ts_add_days(instant, 1)))               // 2023-11-15T22:13:20Z

    let busy = timeline_insert(timeline_from(interval_new(0, 2000)), interval_new(1500, 4000))
    io.print(timeline_duration(busy))                              // 4000

    let daily = schedule_occurrences(schedule_every(span_days(1)), instant, null, 3)
    io.print(len(daily))                                           // 3
}
```

## Types

- **An instant is an `Int`**: epoch milliseconds, UTC. The same unit as Crush's
  own `time.now_ms` / `time.format`, so the two interchange with no conversion.
  One `Int` covers ±292 million years; sub-millisecond precision is not
  modelled.
- **A date is its `Int` day number**, 0 = 1970-01-01. `date_year` /
  `date_month` / `date_day` read the parts back.
- **A span is an `Int`** in milliseconds, positive or negative.
- **An `Interval` is a struct** `{ start, end }`, half-open: it contains its
  start and not its end. Inverted input is normalised by swapping, and an empty
  interval (`start == end`) is how "nothing" is spelled.
- **A timeline is an array of `Interval`** kept canonical: sorted, disjoint,
  merged. Every operation returns a new array.
- **A schedule is a map**: `{"kind": "every" | "months" | "weekdays", …}`.
  Constructors that reject a cadence return `{"kind": "invalid"}`, which
  `schedule_is_valid` reports and which yields no occurrences.

## No nulls

The Crush type checker cannot narrow `optional<T>`: comparing a call result to
`null` and reading a field of a nullable struct are both compile errors. So
fallible operations return `Outcome { ok, value }` (`date_parse`,
`span_parse_iso8601`, `ts_parse_rfc3339`, `schedule_next`), and numeric
constructors document a precondition with a predicate to check it
(`date_valid`, `ts_civil_valid`, `date_ordinal_valid`).

## What is not here

Time zones, the non-Gregorian calendars and HOTP/TOTP. Zones need TZif parsing
and `--fs`; TOTP needs SHA, and Crush has no bitwise operators. Those stay in
Rust behind the `crush-ffi` wrapper in the sibling `kaal-crush-demo`, which is
how a Crush program reaches the real crate.

## Command line (facet)

`examples/kaal-cli/` is a small CLI over the library, built with
[facet](https://github.com/nixpt/facet) — one spec map drives parsing,
`--help`, `--version` and the exit status:

```sh
$ examples/kaal-cli/run.sh date 2024-02-29
2024-02-29 (Thursday)
day number 19782, ISO 2024-W9-4

$ examples/kaal-cli/run.sh add-months 2024-01-31 1     # the day is clamped
2024-02-29

$ examples/kaal-cli/run.sh span P1DT2H
93600000 ms

$ examples/kaal-cli/run.sh nope
kaal: unknown subcommand: nope
Usage: kaal <command> ...
```

Commands: `date`, `add-days`, `add-months`, `at`, `ts-add-days`,
`ts-add-months`, `span`, `span-format`. `run.sh` puts `src/` and the facet
checkout on the import path (`FACET_DIR=` picks another, default `../facet`).
The example imports the library namespaced (`import kaal`, then
`kaal.date_parse(...)`), which keeps its own lines short; facet is imported by
name.

## Tests and style

```sh
./run-tests.sh                 # library
./scripts/style.sh             # polish: fmt --check + lint
./scripts/style.sh --fix       # rewrite with `polish fmt`
examples/kaal-cli/tests.sh     # CLI smoke tests
```

Each `tests/test_*.crush` is a [crush-test](../crush-test) suite: `run-tests.sh`
puts `src/` and `CRUSH_TEST_DIR` (default `../crush-test/src`) on the import
path, and every file exits 0 on success. `tests/test_property.crush` adds
seeded property tests — RFC 3339 round trips, civil fields, date text, interval
length. `crush-pkg build` / `crush-pkg check` also build the package as a
library.

`scripts/style.sh` runs [polish](https://github.com/nixpt/polish)
(`POLISH_DIR=`, default `../polish`) and is strict on both sides: the formatter
must be clean and every lint finding fails, `P-LINE-LEN` included. A formatting
failure prints the patch `polish fmt` would apply (`polish fmt --diff`), so the
fix is visible in the gate's output.

Long import lists are split across several `import` statements of the same
module — a single list cannot be wrapped (a multi-line list does not parse) and
polish never reflows, so `import kaal { a, b }` plus `import kaal { c, d }` is
the shape that fits in 100 columns.

## License

Licensed under either of [MIT](LICENSE-MIT) or [Apache License 2.0](LICENSE-APACHE) at
your option.
