eff Read {
    def read(): Int64
}

eff Emit {
    def emit(e: Int64): Unit
}

eff Stop {
    def stop(): Unit
}

def parse(a: Int64): Unit \ {Read, Emit, Stop} =
    let c = Read.read();
    if (c == 36i64) parse(a + 1i64)                    // '$'
    else if (c == 10i64) { Emit.emit(a); parse(0i64) } // '\n'
    else Stop.stop()

def runDollars(n: Int64): Int64 =
    region rc {
        let s = Ref.fresh(rc, 0i64);
        let i = Ref.fresh(rc, 0i64);
        let j = Ref.fresh(rc, 0i64);
        run {
            parse(0i64)
        } with handler Read {
            def read(_, resume) =
                if (Ref.get(i) > n) Stop.stop()
                else if (Ref.get(j) == 0i64) {
                    Ref.put(Ref.get(i) + 1i64, i);
                    Ref.put(Ref.get(i), j);
                    resume(10i64)
                } else {
                    Ref.put(Ref.get(j) - 1i64, j);
                    resume(36i64)
                }
        } with handler Stop {
            def stop(_, _resume) = ()
        } with handler Emit {
            def emit(e, resume) = { Ref.put(Ref.get(s) + e, s); resume() }
        };
        Ref.get(s)
    }

def main(): Unit \ IO =
    let n = Sys.Env.runWithIO(() -> argN(10i64));
    println(runDollars(n))

def argN(d: Int64): Int64 \ Sys.Env.Env =
    List.head(Sys.Env.getArgs()) |> Option.flatMap(Int64.fromString) |> Option.getWithDefault(d)
