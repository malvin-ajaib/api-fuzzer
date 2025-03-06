# @api-fuzzer/fast-check

While CATS is great for testing REST APIs, it's not suited for other types of APIs, for instance Web Sockets. Furthermore, CATS require up-to-date OpenAPI Specification to work properly. To mitigate the shortcomings of CATS, fast-check will be utilized for customized property-based testing. This framework utilises bun native APIs and npm packages to complement CATS's functionality. However, all tests within fast-check require maintenance if the service under test changes its behavior.

## Getting Started

To install dependencies:

```bash
bun install
```

To run all scenarios:
```bash
bun test
```

To filter which scenarios should be run:
```bash
# run all tests or test suites with "test123" in the name
bun test --test-name-pattern test123
```

To run a specific file:
```bash
bun test ./test/specific.file.test.ts
```