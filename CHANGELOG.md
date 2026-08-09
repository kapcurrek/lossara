# Changelog

All notable changes to Lossara are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## 2026-08-09

### Added

- Navidrome connection setup: a first-run connection screen (reachable from
  Settings) to enter a server URL, username, and password, verify the server
  with a single "Test connection" action, and persist credentials in OS secure
  storage only after a successful test.
- Distinct, non-sensitive error messages for invalid URLs, unreachable hosts,
  timeouts, invalid credentials, and unauthorized responses.
- Settings now shows the current connection and a "Disconnect" action that
  removes all stored credentials.
- A blocking confirmation before connecting to a non-local server over plain
  HTTP; loopback and private-network addresses are exempt.

### Security

- Credentials authenticate via Subsonic token authentication (a fresh
  per-request salt with an MD5 token); the password is never sent in the URL,
  logged, or shown in errors, and is stored only in OS secure storage.

## 2026-08-09

### Added

- Responsive navigation shell with declarative routing (Home, Search, Library,
  Settings). Layout adapts across three breakpoints: bottom navigation
  (compact), icon rail (medium), and full sidebar (expanded). Each route is
  directly addressable, and unfinished screens show intentional empty states.
- Riverpod root scope and `go_router` as the app's state-management and routing
  foundation.

### Changed

- App now renders through `MaterialApp.router`, replacing the single
  placeholder screen with the persistent navigation shell.
