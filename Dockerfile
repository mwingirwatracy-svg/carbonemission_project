# Build the Carbon Emission Calculator with GCC
FROM gcc:14.2 AS build

WORKDIR /app
COPY carbonemission.c .

# Compile all C source files in the project.
RUN gcc -static -o carbonemission carbonemission.c -lm

FROM scratch
ARG VERSION=1.0
LABEL version="${VERSION}"
COPY --from=build /app/carbonemission /carbonemission

# Run as a non-root user (65534 = "nobody")
USER 65534:65534

# Run the calculator when the container starts.
CMD ["./carbon-calculator"]
