# Bob is a static Linux x86-64 binary, so it runs on an empty base image.
# Build:  docker build -t bob:local .
FROM scratch
COPY bob /bob
WORKDIR /work
ENTRYPOINT ["/bob"]
