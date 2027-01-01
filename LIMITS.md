# CLI limits

## legacy-storage

- Value: 32, 8, 64, 256 scalars
- Why: these exported constants and the Spec and Result wrapper records
  preserve source compatibility with CLI 0.1.0 clients.
- At the limit: legacy declaration wrappers return TooMany; parsing cannot
  receive more values than the legacy caller array contains. New code supplies
  its own arrays through the With API and is not held to these values.

`MaxScalar = 256 scalar compatibility constant` is unused, not a parser text
limit. Caller-sized parsing accepts the storage chosen by its caller.

## integer-range

- Value: 922337203685477580, 7 and 8 are the checked decimal-boundary
  pieces for the greatest and least signed INTEGER values.
- Why: integer options expose the Oberon signed integer type and must reject a
  decimal value the host type cannot represent.
- At the limit: Integer accepts the declared inclusive endpoints; an
  unrepresentable or out-of-range decimal reports InvalidValue and preserves
  the prior result.

## long-option-prefix

- Value: 2 bytes (`--`).
- Why: Long options are introduced by the standard two-hyphen
  spelling; the parser scans the name after that fixed prefix.
- At the limit: shorter tokens are handled by the short-option/positional
  rules, never as long options.

