# Project file with schema versions; never overwrite what we cannot read

The Project (LED Controllers added by IP, settings) is saved as versioned
JSON in the app support folder and written atomically (temp file, then
rename). Losing a user's setup is worse than starting empty, so a file from
a newer app version makes the Project read only and is never overwritten, a
broken file is set aside as `.broken-<time>` before anything is saved, and if
that fails the Project turns read only too. Older files are migrated step by
step; each schema version has a sample file in the tests.

## Consequences

- A new kind of entry (e.g. a USB endpoint) needs a new schema version, so
  older apps refuse the file instead of treating it as broken.
- The Level is not saved: the app always starts in Basic.
