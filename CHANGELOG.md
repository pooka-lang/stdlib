# Changelog

All notable changes to the Pooka standard library are documented in this file.

## 0.7.0 - 2026-12-21

### Added

- Add `pooka/resource` to read bytes and UTF-8 text from a package's `priv/` directory in development, shipments, and standalone escripts.

## 0.6.0 - 2026-12-10

### Added

- Add `Instant.microseconds_until` and `time.microseconds_between`, which measure the whole microseconds between two monotonic instants, for intervals too short for a millisecond `Duration`.

### Changed

- `Instant` now reads the monotonic clock in microseconds. A `Duration` between two instants is their difference truncated toward zero to whole milliseconds, so reversing the instants exactly negates it.

## 0.5.0 - 2026-12-07

### Added

- Add `pooka/encoding` for hexadecimal, standard Base64 and URL-safe Base64. Decoding is strict: Base64 accepts only the canonical spelling of each value, with no white space and no non-zero spare bits, so one value has one spelling.
- Add `pooka/crypto`: `random_bytes` from the operating system's secure generator, `hmac` with SHA-256, SHA-384 or SHA-512, constant-time `equal`, and `pbkdf2` key derivation that refuses non-positive iteration counts and lengths.
- Add `hash.sha1`, `hash.sha384` and `hash.sha512`. SHA-1 is documented as only for protocols that require it.
- Add `pooka/calendar` for UTC calendar readings in pure Pooka: convert timestamps to and from `DateTime` for any year, check dates with `date_time`, find weekdays, leap years and month lengths, write RFC 3339, compact AWS-style and HTTP dates, and read RFC 3339 (with offsets) and IMF-fixdate HTTP dates.
- Add `file.info` and `file.link_info`, which report a `FileInfo` with the entry's `FileKind`, size, modification time and permission bits; `link_info` describes a symbolic link instead of following it.
- Add `file.set_mode`, `file.hard_link` (which never replaces an existing name), and `file.delete_all` (recursive, removing symbolic links without following them).
- Add `file.open_new`, which creates a file exclusively and returns a `Writer` with `write` and `close` for writing it in pieces from the opening process.
- Add `process.start` and `process.start_with` for commands that keep running. A `Child` streams its output as `Printed`, reports `Exited` with its status, accepts standard input with `write`, and can be ended with `stop` (SIGTERM) or `kill` (SIGKILL). `StartOptions` sets the working directory, extra environment variables and whether standard error is merged.
- Add `process.find_executable` to look up a command on `PATH`.
- Add `io.columns` and `io.rows` for the size of the terminal on standard output, or `None` when there is no terminal. A device that never answers gives `None` after a second instead of blocking.
- Add `pooka/cleanup`: `always` runs a cleanup after work that returns or crashes, and `on_crash` runs one only when the work crashes. The crash then continues with its original class, reason and stack trace.

### Documentation

- Write every documentation example as a complete program, with `module main`, its imports and `main()`, so each runs as written. 374 examples were top-level fragments, which Pooka cannot compile. 65 missing imports were added, three examples stopped importing the internal `pooka/internal/traversal` module as `list`, and examples that build a value now `echo` it instead of leaving it unused.

## 0.4.1 - 2026-11-21

### Changed

- Return `Nil` from `io.print`, `io.println`, `io.eprint`, and `io.eprintln`. Use the corresponding `try_*` function to handle an output failure.

### Fixed

- Store the native Erlang map directly in each dictionary so updates no longer allocate four closures and a storage wrapper. Lookups call the map bridge directly, and equality compares entries regardless of construction path (#12).

## 0.4.0 - 2026-11-20

### Fixed

- Read files and inspect metadata directly in the calling process, avoiding the shared OTP file-server queue and unnecessary local-time conversions (#8).

- Remove matching string prefixes and suffixes without scanning the remaining text (#9).

## 0.3.1

### Documentation

- Add 47 checked examples for string and byte trees, Dynamic readers, composable decoders and URI helpers.
- Point repository metadata and test badges to `pooka-lang/stdlib`.

## 0.3.0

### Added

- Result collection, flattening, recovery and ordered partitioning; matching Option collection, flattening and lazy alternatives.
- List prefix operations, fixed-size and key-based chunking, grouping, early-stopping folds and reduction; dictionary conflict resolution, selection, dropping and iteration.
- Code-point padding and prefix/suffix removal, explicit UTF-8 byte counts and grapheme-aware splitting, counting, slicing and reversal.
- Immutable `StringTree` and `BytesTree` builders with constant-time appends and iterative rendering. Byte trees also preserve non-byte-aligned bitstrings.
- Checked `Dynamic` capabilities and composable decoders with nested field/index error paths, optional fields, alternatives and record-building helpers.
- Typed URI parsing and recomposition, strict percent encoding/decoding and ordered form query helpers through OTP.

- Compare strings in Unicode code point order with `string.compare`, including stable sorting by string fields (#5).

### Removed

- Remove the benchmark project and keep application examples outside the library repository.

## 0.2.0

### Performance

- Use OTP fast paths for list length, reversal, concatenation and default sorting; join custom-sort runs without rebuilding their accumulated prefix twice (#1).

### Added

- List traversal, splitting, indexed callbacks, pair lookup and short-circuiting Result helpers (#2).
- `Dict.get_or` and `Dict.upsert`, string splitting and codepoint dropping, and exact integer comparison.
- Boundary examples and Pooka tests for empty inputs, callback order, Unicode and early returns.

## 0.1.0

- Initial release of `pooka_stdlib`.
- Licensed under the Apache License, Version 2.0.
