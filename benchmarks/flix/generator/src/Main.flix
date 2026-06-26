eff Yield {
    def give(x: Int64): Unit
}

enum Tree {
    case Leaf
    case Node(Tree, Int64, Tree)
}

enum Gen {
    case Empty
    case Thunk(Int64, Unit -> Gen)
}

def make(n: Int64): Tree =
    if (n == 0i64) Tree.Leaf
    else {
        let t = make(n - 1i64);
        Tree.Node(t, n, t)
    }

def iterate(t: Tree): Unit \ Yield =
    match t {
        case Tree.Leaf => ()
        case Tree.Node(l, v, r) => {
            iterate(l);
            Yield.give(v);
            iterate(r)
        }
    }

def generate(f: Unit -> Unit \ Yield): Gen =
    run {
        f();
        Gen.Empty
    } with handler Yield {
        def give(x, resume) = Gen.Thunk(x, () -> resume())
    }

def sumGen(a: Int64, g: Gen): Int64 =
    match g {
        case Gen.Empty       => a
        case Gen.Thunk(v, f) => sumGen(v + a, f())
    }

def runGenerator(n: Int64): Int64 =
    sumGen(0i64, generate(() -> iterate(make(n))))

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
    println(runGenerator(n))
