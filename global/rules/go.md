---
paths:
  - "**/*.go"
  - "**/go.mod"
  - "**/sqlc.yaml"
  - "**/sqlc.yml"
---
# Go (1.20 to 1.27; check each module's `go` directive)

- Don't return a nil concrete pointer as `error`. The interface then holds a type, so `err != nil` is
  true. Return a literal `nil` instead.
- Don't compare `time.Time` with `==`. Use `t.Equal(u)`, `Before`, `After`; `==` also compares the
  monotonic reading and location.
- Don't put `omitempty` on `time.Time` or struct fields and expect them dropped. Use `omitzero` (Go 1.24+).
- Don't write to a nil map (panics). Reads are fine. Create maps with `make` or a literal.
- Don't `defer` inside a loop body. Move the body into a func so each defer runs per iteration.
- Don't declare slices you want encoded as `[]` with `var s []T`. A nil slice marshals to `null`;
  use `[]T{}`.
- Do wrap errors with `%w` so `errors.Is`/`As` still match. Use `%v` only to hide the cause on purpose.
- Do test wrapped errors with `errors.Is` and `errors.As`, or `errors.AsType[E]` (Go 1.26+). Don't `==`
  or type-switch on them.
- Do combine independent errors with `errors.Join`. It drops nils and returns nil if all are nil.
- Do take `ctx context.Context` as the first parameter. Don't store a Context in a struct field.
- Do use `context.WithoutCancel(ctx)` for background work that must keep values but outlive the request.
- Do use `context.AfterFunc(ctx, f)` to run cleanup when a context ends.
- Don't start a goroutine unless you know how it exits. Tie it to `ctx.Done()` or a closed channel.
- Do use `errgroup.WithContext` (golang.org/x/sync) for fan-out that cancels on the first error.
- Do use `sync.WaitGroup.Go` (Go 1.25+) instead of `Add(1)`, `go`, and `defer Done()`.
- Do use `sync.OnceFunc`, `sync.OnceValue`, or `sync.OnceValues` for lazy init instead of `sync.Once`
  plus a captured variable.
- Don't write `v := v` to copy a loop variable when go.mod says 1.22+; each iteration already has its own.
  Trap: a module whose go.mod says 1.21 or older still shares one variable across iterations.
- Do write `for i := range n` to count (Go 1.22+) and range over iterators (`maps.Keys`, `slices.Values`).
- Do use `slices.Sorted(maps.Keys(m))` for sorted keys and `slices.Collect` over hand-rolled loops.
- Do use the built-in `min`, `max`, and `clear` instead of local helpers.
- Do use `slog` key-value attrs (`slog.String`, `slog.Any`) and the `...Context` methods, not `Sprintf`
  into the message.
- Do use `gin`'s `c.ShouldBind*` when the handler writes its own error response. `c.Bind` writes a 400 itself.
- Don't use a `*gin.Context` after the handler returns or inside a goroutine. Call `c.Copy()` first.
- Trap: a copied gin context still holds `Request`, whose context is canceled when ServeHTTP returns.
  Wrap it in `context.WithoutCancel` for background work.
- Do `defer tx.Rollback(ctx)` right after `pool.Begin`. After Commit it returns `ErrTxClosed`, which is
  harmless.
- Do close every `pgx.Rows` (defer `rows.Close()`) before the connection is reused.
- Do match `errors.Is(err, pgx.ErrNoRows)` for sqlc `:one` queries; they return it when no row matches.
- Don't combine `sqlc.slice` with `emit_prepared_queries: true`. sqlc documents them as incompatible.
- Do use `sqlc.narg()` for optional parameters that must be nullable; use `sqlc.arg()` otherwise.
- Trap: sqlc maps a nullable TEXT to `pgtype.Text` with pgx/v5. Use `pointer: true` or
  `emit_pointers_for_null_types` if you want `*string`.
- Do load AWS config once with `config.LoadDefaultConfig(ctx)` at startup and share clients, not per request.
- Do use the generated AWS SDK v2 paginators (`s3.NewListObjectsV2Paginator`) instead of hand-rolled token
  loops.
- Do use `t.Context()` (Go 1.24+) in tests instead of `context.Background()`.
- Do use `t.Cleanup` for teardown in helpers; it runs after the test and all its subtests finish.
- Do use `testing/synctest.Test` (GA in Go 1.25, no GOEXPERIMENT) to test time-dependent code.
- Trap: call `t.Parallel()` only in tests that share no mutable state; they run alongside other parallel
  tests.
- Trap: Go 1.27 `go test` runs the stdversion vet check by default, and vet printf flags `%w` on a `*E`
  operand.

Sources: https://go.dev/doc/go1.22 (loop vars, range-over-int); https://go.dev/doc/go1.24 (omitzero, t.Context,
B.Loop); https://go.dev/doc/go1.25 (synctest GA, WaitGroup.Go); https://go.dev/doc/go1.26 (errors.AsType);
https://go.dev/doc/go1.27 (vet/stdversion); https://go.dev/doc/faq#nil_error; https://go.dev/wiki/CodeReviewComments;
installed Go 1.27.4 GOROOT src (context/context.go, time/time.go, encoding/json/encode.go, errors/, fmt/errors.go,
sync/, log/slog/doc.go, testing/); gin v1.12.0 context.go; pgx v5.11.0 tx.go, rows.go, conn.go; sqlc v1.29.0 docs
(howto/select.md, howto/named_parameters.md, reference/datatypes.md); aws-lambda-go v1.55.1 lambda/invoke_loop.go;
aws-sdk-go-v2 config v1.33.10 config.go; s3 v1.103.3 api_op_ListObjectsV2.go.
