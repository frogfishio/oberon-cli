# CLI · current scope

The original [proposal](evidence/archive/TODO.md) is preserved. The 0.1.0
candidate provides scoped flags and bounded integers, one selected command,
owned result strings, structured issues, generated help and an optional process
adapter. The source checkout includes synthetic and real-process clients.

- [x] Exercise grouped and long flags, attached and separate values, `--`,
  scope, exact diagnostics, preserved results, Unicode and hidden-value redaction.
- [x] Run generated help, clean and failing process vectors, mutations and the
  installed consumer against the published compiler and exact stdlib.
- [ ] Consider additional option kinds, case filtering and richer help policy
  only after a concrete consumer establishes their contract.
