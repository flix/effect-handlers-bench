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

def argN(default: Int64): Int64 \ Sys.Env.Env =
    match List.head(Sys.Env.getArgs()) {
        case Some(s) => match Int64.fromString(s) {
            case Some(v) => v
            case None    => default
        }
        case None => default
    }

def main(): Unit \ IO =
    let n = Sys.Env.runWithIO(() -> argN(10i64));
    println(runSieve(n))
