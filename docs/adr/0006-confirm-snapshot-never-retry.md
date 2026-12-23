# Confirmation and Snapshot before every write, never retry

Writes change a live LED wall; a repeated or unexpected write can be visible
to an audience or, for flash, permanent. Every write to an LED Controller or
a Receiving Card therefore runs only through an explicit method call after
the user confirmed it and after a Snapshot of the affected values was taken.
Writes are never retried automatically: a failed write is reported and the
user decides. Only the connection itself reconnects with back-off.

Confirmation by risk (enforced with #11 and #33; today only the dialog and
the never-retry rule exist): real-time writes to RAM are confirmed once when
[arming](../../CONTEXT.md) Live Mode; other RAM writes on each action (from Level Advanced); flash
writes on each action with a plan and a typed confirmation word, at Level
Expert only.

## Consequences

- Automated tests never write to hardware; they use Capture replay or the
  in-memory demo. Writes to the real VX1000 Pro happen only when the user
  explicitly allows it in the session.
