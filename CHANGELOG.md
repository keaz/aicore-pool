# Changes

## 0.1.0 (not released yet)

The first version. The module was `std.pool` in the standard library before. The names, the types and the rules are the same, with these differences:

- `new_pool` has the effect `time` and needs the capability `time`, because the pool measures its limits with a clock.
- `acquire`, `pool_stats` and `close_pool` need the capability `concurrency`, because each of them opens a channel for the answer of the pool.
- `idle_timeout_ms`, `max_lifetime_ms`, `health_check_ms` and `acquire_timeout_ms` are real milliseconds. They were turns of a loop, which are longer on a machine with much work.
- Callers of `acquire` get connections in the order in which they came.
- `acquire` returns the error of `create`, not only `ConnectionFailed`.
- `pool_stats` waits for the answer of the pool. It does not return zeros because the pool was slow.
- After an error of `create` for `min_size`, the pool tries again after a second.
- A pool that nobody uses wakes up 50 times in a second, not 1,000 times.
