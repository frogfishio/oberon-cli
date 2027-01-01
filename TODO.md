# CLI · current scope

The original [proposal](../oberon-ecosystem/history/cli/evidence/archive/TODO.md) is preserved. The 0.1.0
candidate provides scoped flags and bounded integers, one selected command,
owned result strings, structured issues, generated help and an optional process
adapter. The source checkout includes synthetic and real-process clients.

- [x] Exercise grouped and long flags, attached and separate values, `--`,
  scope, exact diagnostics, preserved results, Unicode and hidden-value redaction.
- [x] Cover generated help, process vectors, mutations and the installed
  consumer through the library bar.
- [ ] Consider additional option kinds, case filtering and richer help policy
  only after a concrete consumer establishes their contract.
