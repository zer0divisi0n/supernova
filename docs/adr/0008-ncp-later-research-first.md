# NCP Cabinet Files later, research first, files never modified

NCP files bundle Receiving Card firmware, RCFGX and further data per Cabinet
Type, and their format is not public. They are integrated after the RCFGX
path works: first research the format and transfer, then keep NCP files in
the Cabinet Library and read cabinet info, then Smart Sending (parameters
only), and Full Data with firmware last (M7). NCP files are never modified.

## Consequences

- Firmware writes come last because they carry the highest risk; they fall
  under the flash rules of ADR 0006.
