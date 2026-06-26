eff State {
    def get(): Int64
    def set(i: Int64): Unit
}

def countdown(): Int64 \ State =
    let i = State.get();
    if (i == 0i64) i
    else {
        State.set(i - 1i64);
        countdown()
    }

def runCountdown(n: Int64): Int64 =
    region rc {
        let s = Ref.fresh(rc, n);
        run {
            countdown()
        } with handler State {
            def get(_, resume) = resume(Ref.get(s))
            def set(i, resume) = { Ref.put(i, s); resume() }
        }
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
    println(runCountdown(n))
