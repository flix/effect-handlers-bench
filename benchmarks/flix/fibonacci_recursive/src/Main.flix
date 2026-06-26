def fib(n: Int64): Int64 =
    if (n == 0i64) 0i64
    else if (n == 1i64) 1i64
    else fib(n - 1i64) + fib(n - 2i64)

def argN(default: Int64): Int64 \ Sys.Env.Env =
    match List.head(Sys.Env.getArgs()) {
        case Some(s) => match Int64.fromString(s) {
            case Some(v) => v
            case None    => default
        }
        case None => default
    }

def main(): Unit \ IO =
    let n = Sys.Env.runWithIO(() -> argN(5i64));
    println(fib(n))
