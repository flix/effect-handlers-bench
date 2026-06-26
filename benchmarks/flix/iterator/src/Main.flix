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
    println(runIterator(n))
