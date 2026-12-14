---
paths:
  - "**/*.tsp"
  - "**/tspconfig.yaml"
  - "**/openapi*.yaml"
  - "**/openapi*.yml"
  - "**/openapi*.json"
  - "**/*.openapi.yaml"
---
# OpenAPI 3.0 and 3.1, TypeSpec 1.11 (@typespec/openapi3 1.11.0, @typespec/versioning 0.81.0)

- Do write nullable in OpenAPI 3.0 as `nullable: true` next to a `type`. It adds `null` only when
  `type` is set in the same schema.
- Don't write `type: [string, "null"]` in a 3.0 document. Null is not a type in 3.0.
- Do use `type: [x, "null"]` only in 3.1 documents. 3.1 bases its data types on JSON Schema 2020-12.
- Do list a property in `required` only when every valid instance must contain it. Adding a name
  to `required` on an existing schema changes which payloads are valid.
- Do combine `nullable: true` with `required` deliberately. A required nullable property must still
  be present, with a null value allowed.
- Do write date-time strings as RFC 3339 with an explicit offset, `Z` for UTC.
- Don't switch an existing field between formats (RFC 3339 string vs integer epoch milliseconds). Keep the
  format an existing field already uses.
- Do use `application/problem+json` (RFC 9457 members `type`, `title`, `status`, `detail`,
  `instance`) when you design a new error contract. Don't mix error shapes inside one API. In an
  API that already has its own error shape, match it.
- Don't assume a declared version enum makes a change version-specific. Put `@added`, `@removed`,
  or `@renamedFrom` on the affected types or properties.
- Trap: TypeSpec unions with `null` can emit invalid OpenAPI 3.0 output. The openapi3 changelog
  records a fix for `string | int32 | null` in #12631 (1.19.0), so check the emitted output for any
  `| null` union on older emitters before shipping.

Sources: https://spec.openapis.org/oas/v3.0.3.html (Schema Object: nullable, required) ;
https://spec.openapis.org/oas/v3.1.0.html (section 4.4 Data Types, JSON Schema 2020-12) ;
https://www.rfc-editor.org/rfc/rfc3339.html ; https://www.rfc-editor.org/rfc/rfc9457.html ;
https://typespec.io/docs/libraries/versioning/reference/decorators/ (names only) ;
https://raw.githubusercontent.com/microsoft/typespec/main/packages/openapi3/CHANGELOG.md
