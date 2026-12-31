# Retry for Liyana

Repeats an operation that can fail for a short time, with waiting times that grow. This is a package for the programming language [Liyana](https://github.com/keaz/aicore).

```toml
[dependencies]
retry = { git = "https://github.com/keaz/aicore-retry", tag = "v0.1.0" }
```

```liyana
import retry;
import std.io;
import std.net;
import std.rand;
import std.time;

fn main() -> Int effects { io, net, rand, time } capabilities { io, net, rand, time } {
    let done = retry(default_retry_config(), || -> Result[TcpStream, String] {
        match tcp_connect("127.0.0.1:5432", 1000) {
            Ok(stream) => Ok(stream),
            Err(_) => Err("no connection"),
        }
    });
    match done.result {
        Ok(_) => println_str(f"connected with call {done.attempts}"),
        Err(error) => println_str(f"gave up after {done.attempts} calls: {error}"),
    }
    0
}
```

[examples/retry_with_jitter.liy](examples/retry_with_jitter.liy) is a program that always gives the same output.

## `retry`

`retry(config, operation)` calls `operation` until it returns `Ok`, but at most `max_attempts` times. The result has the first value or the last error, the number of calls (`attempts`) and the time of everything (`elapsed_ms`).

| Field of `RetryConfig` | Meaning | `default_retry_config()` |
| --- | --- | --- |
| `max_attempts` | The most calls, at least 1 | 4 |
| `initial_backoff_ms` | The time before the second call | 25 |
| `backoff_multiplier` | Each wait is the one before, times this number | 2 |
| `max_backoff_ms` | No wait is longer, also not with the random part | 1000 |
| `jitter_enabled` | Whether each wait gets a random part | `true` |
| `jitter_ms` | The most milliseconds of the random part | 10 |

The random part comes from `std.rand`, so `seed` makes it the same in each run.

Repeat only operations that can run twice. A request that was lost on the way back did its work already.

## `with_timeout`

`with_timeout(timeout_ms, operation)` returns `Err("deadline exceeded")` when the operation took `timeout_ms` or longer. **It does not stop the operation, and it does not come back earlier**: the caller waits until the operation is done. An operation of 10 seconds with a limit of 1 second gives the error after 10 seconds. What it did stays, and its value is lost. Nothing can stop a running function from outside, so for a limit on the wait itself, give the operation one, as `tcp_connect` in the example has it.

## Work on the package

`./ci.sh` checks the format, the types, the tests, the examples and the memory. `LIYANA=<path> ./ci.sh` uses another compiler.

- The package is written in Liyana. It has no intrinsic function and no C code.
- When it needs something that only the compiler or `std` can give, the general feature gets an issue in the compiler repository.

## License

Apache License 2.0 ([LICENSE-APACHE](LICENSE-APACHE)) or MIT license ([LICENSE-MIT](LICENSE-MIT)), as you choose.
