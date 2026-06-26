type alias Chr = Int64

eff Read {
    def read(): Chr
}

eff Emit {
    def emit(e: Int64): Unit
}

eff Stop {
    def stop(): Unit
}

def newline(): Chr = 10i64
def isNewline(c: Chr): Bool = c == 10i64
def dollar(): Chr = 36i64
def isDollar(c: Chr): Bool = c == 36i64

def parse(a: Int64): Unit \ {Read, Emit, Stop} =
    let c = Read.read();
    if (isDollar(c)) parse(a + 1i64)
    else if (isNewline(c)) { Emit.emit(a); parse(0i64) }
    else Stop.stop()

def sum(action: Unit -> Unit \ ef): Int64 \ (ef - Emit) =
    region rc {
        let s = Ref.fresh(rc, 0i64);
        run {
            action()
        } with handler Emit {
            def emit(e, resume) = { Ref.put(Ref.get(s) + e, s); resume() }
        };
        Ref.get(s)
    }

def catch1(action: Unit -> Unit \ ef): Unit \ (ef - Stop) =
    run {
        action()
    } with handler Stop {
        def stop(_, _resume) = ()
    }

def feed(n: Int64, action: Unit -> Unit \ ef): Unit \ ((ef - Read) + Stop) =
    region rc {
        let i = Ref.fresh(rc, 0i64);
        let j = Ref.fresh(rc, 0i64);
        run {
            action()
        } with handler Read {
            def read(_, resume) =
                if (Ref.get(i) > n) Stop.stop()
                else if (Ref.get(j) == 0i64) {
                    Ref.put(Ref.get(i) + 1i64, i);
                    Ref.put(Ref.get(i), j);
                    resume(newline())
                } else {
                    Ref.put(Ref.get(j) - 1i64, j);
                    resume(dollar())
                }
        }
    }

def run1(n: Int64): Int64 =
    sum(() -> catch1(() -> feed(n, () -> parse(0i64))))

def main(): Unit \ IO =
    let n = Sys.Env.runWithIO(() -> argN(10i64));
    println(run1(n))

def argN(d: Int64): Int64 \ Sys.Env.Env =
    List.head(Sys.Env.getArgs()) |> Option.flatMap(Int64.fromString) |> Option.getWithDefault(d)
