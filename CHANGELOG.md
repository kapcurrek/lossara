# Changelog

All notable changes to Lossara are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## 2026-08-09

### Fixed

- Connection setup no longer hangs on "Test connection": the form now always
  resolves to the Home route on success or a visible error message, instead of
  leaving the button stuck in an infinite loading state when an unexpected
  error occurs during the connect flow.
- Credential storage on the sandboxed macOS app: added the
  `keychain-access-groups` entitlement so `flutter_secure_storage` can write to
  and read from the Keychain (writes previously failed with
  `errSecMissingEntitlement`). Building the macOS app now requires development
  signing. See ADR-003.

## 2026-08-09

### Added

- Single Navidrome API client (`NavidromeApiClient`) as the sole boundary for
  all server requests. It is the only component that builds Subsonic
  authentication parameters (a fresh per-request salt, derived token, and the
  fixed client/version fields) and the only one that performs HTTP calls to
  Navidrome.
- Typed JSON DTOs for the Subsonic response envelope and the `getAlbumList2`
  payload, with a mapping to a transport-agnostic `Album` domain model.
  Identifiers are kept as strings and fields the server may omit remain
  optional. DTO code is generated and reproducible via the documented build
  command.
- Reusable `ApiFailure` classification for API-layer errors, kept separate from
  the connection screen's user-facing failures.

### Changed

- The connection "Test connection" flow now runs through the shared API client
  instead of building its own request. Authentication and error handling live in
  one place; the connection layer only translates API failures into its own
  messages. No user-visible behavior changed.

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
