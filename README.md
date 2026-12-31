# Pools for Liyana

A pool of connections with limits, waiting and health checks. This is a package for the programming language [Liyana](https://github.com/keaz/aicore).

Use it for values that are expensive to make and that several tasks share, such as database connections.

```toml
[dependencies]
pool = { git = "https://github.com/keaz/aicore-pool", tag = "v0.1.0" }
```

```liyana
import pool;
import std.concurrent;
import std.time;

struct Conn {
    id: Int,
}

fn main() -> Int effects { concurrency, time } capabilities { concurrency, time } {
    let started = new_pool(
        PoolConfig {
            min_size: 1,
            max_size: 5,
            acquire_timeout_ms: 1000,
            idle_timeout_ms: 30000,
            max_lifetime_ms: 0,
            health_check_ms: 5000,
        },
        || -> Result[Conn, PoolError] { Ok(Conn { id: 1 }) },
        |conn: Conn| -> Bool { conn.id > 0 },
        |conn: Conn| -> () { },
    );
    let Ok(conns) = started else {
        return 1;
    };
    match acquire(conns) {
        Ok(conn) => release(conn),
        Err(_) => (),
    }
    close_pool(conns);
    0
}
```

[examples/connection_pool.liy](examples/connection_pool.liy) is a program with several tasks.

## Functions

| Function | What it does |
| --- | --- |
| `new_pool(config, create, health_check, destroy)` | Starts a pool. The three functions make, check and end a connection. |
| `acquire(pool)` | Lends a connection, or waits for one. |
| `release(conn)` | Gives a connection back. |
| `discard(conn)` | Gives back a connection that does not work any more. The pool destroys it. |
| `pool_stats(pool)` | The numbers of the pool: `total`, `idle`, `in_use`, `created`, `destroyed`. |
| `close_pool(pool)` | Ends the pool. The free connections are gone when it returns. |

`PoolError` says why there is no connection: `Timeout`, `Closed`, `ConnectionFailed`, and `MaxSizeReached` or `HealthCheckFailed` when your `create` returns them.

## Rules of a pool

- **Limits.** The pool has at least `min_size` connections and never more than `max_size`. When `create` fails for `min_size`, the pool tries again after a second.
- **Waiting.** `acquire` waits up to `acquire_timeout_ms`. Callers get connections in the order in which they came. A connection for a caller that gave up is free for the next one.
- **Time limits.** A free connection goes after `idle_timeout_ms` without use, or at the age of `max_lifetime_ms`. The pool never destroys a connection in use because of its age. 0 switches a limit off. The pool looks at least every 20 milliseconds.
- **Health.** The pool calls `health_check` for a free connection every `health_check_ms`. A connection that fails goes.
- **One task.** Each pool has one task, which calls `create`, `health_check` and `destroy` one after the other. A slow `create` lets all callers wait. Do not call `acquire` of the same pool in these functions.
- **The end.** `close_pool` ends the pool for all copies and returns when the free connections are destroyed. Without it, the pool ends a moment after its last copy is gone. Call `close_pool` when the program ends right after that.
- **Connections in use.** The end of a pool does not touch them. A connection works until its loan ends, and `release` or `discard` destroys it then. So a function can make a pool and return a connection of it.
- **Lost loans.** A connection that goes away without `release` or `discard` keeps its place in the pool. The pool destroys it when it has ended and nobody has a copy of the pool or another connection of it.

`new_pool` returns `ConnectionFailed` when the program cannot start a task or open a channel.

## Work on the package

`./ci.sh` checks the format, the types, the tests, the examples and the memory. `LIYANA=<path> ./ci.sh` uses another compiler.

- The package is written in Liyana. It has no intrinsic function and no C code.
- When it needs something that only the compiler or `std` can give, the general feature gets an issue in the compiler repository.

## License

Apache License 2.0 ([LICENSE-APACHE](LICENSE-APACHE)) or MIT license ([LICENSE-MIT](LICENSE-MIT)), as you choose.
