# Changelog

## 0.1.1

Fixed

- `span_parse_iso8601`: a fraction on hours is now scaled (`PT0.5H` is 1800000 ms, `PT1.5H` is 5400000 ms); it was added as plain milliseconds. Fractions on days and minutes stay rejected. Empty `T` part (`P1DT`), duplicate units (`PT1H1H`) and out-of-order units (`PT1S1H`) are now rejected.
- `schedule_next` (monthly): solved arithmetically instead of stepping up to 1200 cadences, so far-future queries (anchor 2024-01-31, after 2124-03-01 gives 2124-03-31) succeed and fit the default `crush run` step quota.
- `ts_parse_rfc3339` rejects instants whose UTC value falls outside 0001-01-01..9999-12-31 (`0001-01-01T00:00:00+00:01`, `9999-12-31T23:59:59-00:01`).
- `date_to_string` signs negative years (`-0005-06-01`) instead of printing garbage.
- `date_add_months` (and so `ts_add_months`) throws when the result is outside years 1..9999. `date_add_days` and `ts_add_days` are bounded the same way, and `date_valid` / `date_ordinal_valid` reject years past 9999.
- `schedule_occurrences`, `schedule_next` and `schedule_timeline` never yield an instant outside 0001-01-01..9999-12-31T23:59:59.999Z, for every cadence (`every`, `months` including years, `weekdays`). A schedule that reaches the upper edge stops cleanly: no further occurrences, `schedule_next` has `ok` false, nothing throws. An anchor outside the range yields none. Huge spans and month counts no longer overflow.
- `span_to_iso8601` handles the minimum Int.
- `interval_chunks` throws past `interval_chunks_max()` (100000) pieces; it, the timeline builders and `schedule_occurrences` append with `push` instead of rebuilding the array (O(n) instead of O(n^2)).

Documented

- 23:59:60 (leap second) and year 0000 are rejected.
- Spans should stay within +/-(2^63 - 1) ms; `span_neg`/`span_abs` on the minimum Int overflow.

## 0.1.0

First public release.
