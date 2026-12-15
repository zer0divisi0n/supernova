# NCP Cabinet Files later, research first, files never modified

NCP files bundle Receiving Card firmware, RCFGX (NovaStar's Receiving Card
configuration file) and further data per Cabinet Type, and their format is
not public. They are integrated after the RCFGX
path works: first research the format and transfer, then keep NCP files in
the Cabinet Library and read cabinet info, then Smart Sending (NovaStar's term for
sending only the parameters), and Full Data (parameters plus firmware) last,
in milestone M7 after the first release. NCP files are never modified.

## Consequences

- Firmware writes come last because they carry the highest risk; they fall
  under the flash rules of ADR 0006.
