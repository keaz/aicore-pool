# Changes

## Not released yet

- The files of the package have the names of Liyana, the new name of the language: `.liy` and `liyana.toml`. A program with the former names can use the package too, with Liyana 0.3.0 or newer.

## 0.1.0 (2026-12-26)

The first version. The module was `std.pool` in the standard library before. The names, the types and the rules are the same, with these differences:

- `new_pool` has the effect `time` and needs the capability `time`, because the pool measures its limits with a clock.
- `acquire`, `pool_stats` and `close_pool` need the capability `concurrency`, because each of them opens a channel for the answer of the pool. `acquire` also has the effect `time` and needs the capability `time`, for its limit.
- `idle_timeout_ms`, `max_lifetime_ms`, `health_check_ms` and `acquire_timeout_ms` are real milliseconds. They were turns of a loop, which are longer on a machine with much work.
- The end of a pool does not destroy a connection that is in use. `release` or `discard` destroys it. `close_pool` and the loss of the last copy destroyed it before, while the caller still used it.
- Callers of `acquire` get connections in the order in which they came.
- `acquire` returns the error of `create`, not only `ConnectionFailed`.
- `pool_stats` waits for the answer of the pool. It does not return zeros because the pool was slow.
- After an error of `create` for `min_size`, the pool tries again after a second.
- A pool that nobody uses wakes up 50 times in a second, not 1,000 times.
