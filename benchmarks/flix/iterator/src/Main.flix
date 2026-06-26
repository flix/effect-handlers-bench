eff Emit {
    def emit(e: Int64): Unit
}

def range(l: Int64, u: Int64): Unit \ Emit =
    if (l > u) ()
    else {
        Emit.emit(l);
        range(l + 1i64, u)
    }

def runIterator(n: Int64): Int64 =
    region rc {
        let s = Ref.fresh(rc, 0i64);
        run {
            range(0i64, n)
        } with handler Emit {
            def emit(e, resume) = { Ref.put(Ref.get(s) + e, s); resume() }
        };
        Ref.get(s)
    }

def main(): Unit \ IO =
    let n = Sys.Env.runWithIO(() -> argN(5i64));
    println(runIterator(n))

def argN(d: Int64): Int64 \ Sys.Env.Env =
    List.head(Sys.Env.getArgs()) |> Option.flatMap(Int64.fromString) |> Option.getWithDefault(d)
