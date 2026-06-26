FROM effecthandlers/effect-handlers:base

# Install Java (Flix 0.74.0 requires Java 21+), curl, and make (drives the benchmark Makefile)
RUN sudo apt-get update && \
    sudo apt-get install -y openjdk-21-jdk-headless curl make

# Install Flix 0.74.0 (a self-contained compiler jar)
RUN sudo mkdir -p /opt/flix && \
    sudo curl -sSL -o /opt/flix/flix.jar \
        https://github.com/flix/flix/releases/download/v0.74.0/flix.jar

# The benchmarks/flix Makefile picks up the compiler jar from $FLIX_JAR.
ENV FLIX_JAR=/opt/flix/flix.jar

# Final steps
ENV DEBIAN_FRONTEND=teletype
CMD ["/bin/bash"]
