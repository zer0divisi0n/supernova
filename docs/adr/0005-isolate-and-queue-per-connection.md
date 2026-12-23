# Own isolate and one queue per connection

LED Controllers answer exactly one request at a time, real-time values
(brightness sliders) must not wait behind monitoring, and socket work must
not stall the UI. Each TCP connection therefore runs transport, codec and
request queue in its own isolate; the logic sends register accesses as
messages and receives responses, errors and frames back. The queue keeps one
request open, orders real-time before operation before monitoring, replaces
a waiting real-time value of the same Command and sends at most about ten
real-time values per second.

## Consequences

- Messages carry resolved register accesses, not Commands: the command
  catalog stays in `core`.
- A crashed isolate fails its open calls and is replaced on the next connect.
- The in-memory demo and tests use the same queue in the current isolate.
