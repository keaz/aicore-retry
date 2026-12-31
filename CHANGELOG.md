# Changes

## Not released yet

- The files of the package have the names of Liyana, the new name of the language: `.liy` and `liyana.toml`. A program with the former names can use the package too, with Liyana 0.3.0 or newer.

## 0.1.0 (2026-12-26)

The first version. The module was `std.retry` in the standard library before. The names, the types and the rules are the same, with these differences:

- `retry` needs the capabilities `rand` and `time`, and `with_timeout` needs `time`, because they call the public functions of `std.rand` and `std.time`.
- A single wait is at most 2,147,483,647 milliseconds (about 24 days). Larger numbers in the configuration count as this one.
