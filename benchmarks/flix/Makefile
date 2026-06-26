# Flix port of the effect-handlers benchmark suite.
#
# Flix targets the JVM: there is no native binary. Each benchmark is a Flix
# project (flix init) compiled to a self-contained fat-jar via `flix build-fatjar`
# (output: <benchmark>/artifact/<benchmark>.jar). The `build` target also emits an
# executable `main` wrapper per benchmark so the harness can invoke `<benchmark>/main <args>`
# exactly like the other languages. Every reported timing therefore includes JVM
# startup (~0.3-0.5s), which is inherent to a JVM target.

# Compiler jar location. In the Docker image $FLIX_JAR is exported (see systems/flix/Dockerfile);
# for a local checkout it defaults to flix.jar in the repository root.
FLIX_JAR ?= $(abspath ../../flix.jar)
FLIX := java -jar $(FLIX_JAR)

# JVM flags for the wrapper: large stack for deep recursion / deep handler stacks,
# large heap for the lazy generator / wide non-deterministic search, and the serial
# GC to avoid parallel-GC variance on short-lived, single-threaded benchmark runs.
JVMFLAGS := -Xss512m -Xmx8g -XX:+UseSerialGC

# value first, ref second (Flix Ref.put). $$ escapes for the generated shell script.
define build_one
	cd $(1) ; $(FLIX) build-fatjar
	printf '#!/bin/sh\nexec java $(JVMFLAGS) -jar "$$(dirname "$$0")"/artifact/*.jar "$$@"\n' > $(1)/main
	chmod +x $(1)/main
endef

bench: build
	hyperfine --export-csv results.csv \
		'countdown/main 200000000' \
		'fibonacci_recursive/main 42' \
		'product_early/main 100000' \
		'iterator/main 40000000' \
		'nqueens/main 12' \
		'generator/main 25' \
		'tree_explore/main 16' \
		'triples/main 300 300' \
		'parsing_dollars/main 20000' \
		'resume_nontail/main 20000' \
		'handler_sieve/main 60000'

test: build
	cd countdown ; ./main 5 > actual ; echo 0 > expected ; diff expected actual
	cd fibonacci_recursive ; ./main 5 > actual ; echo 5 > expected ; diff expected actual
	cd product_early ; ./main 5 > actual ; echo 0 > expected ; diff expected actual
	cd iterator ; ./main 5 > actual ; echo 15 > expected ; diff expected actual
	cd nqueens ; ./main 5 > actual ; echo 10 > expected ; diff expected actual
	cd generator ; ./main 5 > actual ; echo 57 > expected ; diff expected actual
	cd tree_explore ; ./main 5 > actual ; echo 946 > expected ; diff expected actual
	cd triples ; ./main 10 > actual ; echo 779312 > expected ; diff expected actual
	cd parsing_dollars ; ./main 10 > actual ; echo 55 > expected ; diff expected actual
	cd resume_nontail ; ./main 5 > actual ; echo 37 > expected ; diff expected actual
	cd handler_sieve ; ./main 10 > actual ; echo 17 > expected ; diff expected actual

build:
	$(call build_one,countdown)
	$(call build_one,fibonacci_recursive)
	$(call build_one,product_early)
	$(call build_one,iterator)
	$(call build_one,nqueens)
	$(call build_one,generator)
	$(call build_one,tree_explore)
	$(call build_one,triples)
	$(call build_one,parsing_dollars)
	$(call build_one,resume_nontail)
	$(call build_one,handler_sieve)

clean:
	-rm -r */artifact/
	-rm -r */build/
	-rm -r */lib/
	-rm */main
	-rm */expected
	-rm */actual
	-rm results.csv

.PHONY: bench test build clean
