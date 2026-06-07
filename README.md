# cel-cr

Crystal port of https://github.com/cel-rust/cel-rust

A **[Common Expression Language (CEL)](https://github.com/google/cel-spec)** parser and interpreter for Crystal. CEL is a non-Turing complete language designed for simplicity, speed, safety, and portability.

**Source of truth:** [cel-rust v0.13.0](https://github.com/cel-rust/cel-rust) (vendored at `vendor/cel-rust/`)

## Installation

1. Add the dependency to your `shard.yml`:

   ```yaml
   dependencies:
     cel-cr:
       github: dsisnero/cel-cr
   ```

2. Run `shards install`

## Usage

```crystal
require "cel-cr"
```

## Upstream README Highlights

The upstream [cel-rust](https://github.com/cel-rust/cel-rust) provides a Rust implementation of the Common Expression Language. CEL's C-like syntax looks nearly identical to equivalent expressions in C++, Go, Java, and TypeScript. CEL is ideal for lightweight expression evaluation when a fully sandboxed scripting language is too resource intensive.

```java
// Check whether a resource name starts with a group name.
resource.name.startsWith("/groups/" + auth.claims.group)
```

```go
// Determine whether the request is in the permitted time window.
request.time - resource.age < duration("24h")
```

```typescript
// Check whether all resource names in a list match a given filter.
auth.claims.email_verified && resources.all(r, r.startsWith(auth.claims.email))
```

## Development

See [docs/development.md](docs/development.md) for development setup and workflow.

## Contributing

1. Fork it (<https://github.com/dsisnero/cel-cr/fork>)
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create a new Pull Request

## Contributors

- [Dominic Sisneros](https://github.com/dsisnero) - creator and maintainer
