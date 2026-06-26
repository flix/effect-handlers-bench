eff Prime {
    def prime(e: Int64): Bool
}

def primes(i: Int64, n: Int64, a: Int64): Int64 \ Prime =
    if (i >= n) a
    else if (Prime.prime(i))
        run {
            primes(i + 1i64, n, a + i)
        } with handler Prime {
            def prime(e, resume) =
                resume(if (Int64.modulo(e, i) == 0i64) false else Prime.prime(e))
        }
    else primes(i + 1i64, n, a)

def runSieve(n: Int64): Int64 =
    run {
        primes(2i64, n, 0i64)
    } with handler Prime {
        def prime(_e, resume) = resume(true)
    }

def main(): Unit \ IO =
    let n = Sys.Env.runWithIO(() -> argN(10i64));
    println(runSieve(n))

def argN(d: Int64): Int64 \ Sys.Env.Env =
    List.head(Sys.Env.getArgs()) |> Option.flatMap(Int64.fromString) |> Option.getWithDefault(d)
