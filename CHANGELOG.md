# Changelog

All notable changes to Lossara are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## 2026-08-10 - macOS audio playback proof of concept

### Added

- Audio playback foundation (§ 4.1): a narrow, platform-agnostic Dart
  `AudioPlayerContract` with an explicit observed lifecycle (loading, ready,
  playing, paused, stopped, completed, failed) and a project-owned `AudioFailure`
  type. A native macOS adapter implemented with AVFoundation sits behind the
  contract over Flutter method/event channels and reports only observed state —
  it makes no output-quality claim. The data layer gains a `StreamUriBuilder`
  that produces authenticated Subsonic `stream` URLs with no transcoding
  parameters (original file preferred), mirroring the cover-art builder. A
  developer-only proof-of-concept route (`/dev/playback-poc`, outside the
  navigation shell) streams one real track by id and shows its live lifecycle,
  proving play/pause/resume/stop/complete on macOS. A fake contract and unit
  tests cover URL construction, delegation, and lifecycle relay. See
  `ADR-004-macos-audio-playback-avfoundation.md`.

## 2026-08-10 - Added library search

### Added

- Search screen: entering a query now searches the connected Navidrome library
  (`search3`) and shows real matches grouped into Artists, Albums, and Tracks
  sections. Input is debounced so typing does not fire a request per keystroke,
  whitespace-only input sends nothing, and a slow response for an older query
  can never overwrite the results of a newer one. The UI distinguishes five
  honest states: empty query, searching, no results, a recoverable server
  failure with retry, and populated results. Album rows open the existing album
  detail screen; artist and track rows are display-only until their own screens
  exist. Each result row shows artwork — artist image, album cover, or the
  track's album cover — via a dedicated compact 256 px `search-256` cache
  variant. Track rows mirror the album track list: the track's artist as the
  subtitle, a red surround badge inline beside the title for multichannel
  sources (4+ channels — 5.1/6.1/7.1, or `N.0` for 4- and 5-channel layouts),
  and a source-format tag (e.g. `FLAC · 24/96`) on the right. The debounce
  interval is provider-driven so it is deterministic under test.

## 2026-08-09 - Added album detail screen with tracklist

### Added

- Album detail screen: opening a recently-added album now loads the real
  album from Navidrome (`getAlbum`) and shows its artwork, title, artist, and
  a metadata line (year, genre, track count, total duration) above the track
  list. Each track row shows its number, title, a source-only quality tag, and
  duration; long titles truncate rather than wrapping. Loading, empty, and
  recoverable-error (with retry) states are all handled. The detail route is
  nested in the Home branch, so returning preserves the Home grid state.
  Artwork uses a dedicated 1024 px `detail-1024` cache variant. Tapping a
  track does not attempt playback yet.
- Track-row quality tags read source metadata only — never an output or
  playback claim: lossless PCM shows bit depth and sample rate (e.g.
  `FLAC · 24/96`), lossy formats show the bitrate (e.g. `MP3 320kbps`), and
  1-bit Direct Stream sources are named by their DSD rate (e.g. `DSF128`).
  Multichannel tracks additionally get a red surround badge next to the title
  (6 channels → `5.1`, 8 → `7.1`); mono, stereo, and ambiguous channel counts
  get no badge. The duration column is fixed-width so tags stay vertically
  aligned across rows.

- Home album artwork is now delivered through the Navidrome `getCoverArt`
  endpoint with a server-side `size` request instead of full-resolution
  originals, and is disk-cached on device. Authenticated cover-art URL and
  cache-key construction is centralized in the data layer
  (`CoverArtUriBuilder` / `CoverArtRef`); the Home grid never assembles
  Subsonic parameters itself. Each cell shows a neutral placeholder while
  loading and a safe fallback on error, so the grid never collapses.

### Fixed

- Home cover art no longer reloads when the viewport, breakpoint, or device
  changes. Home now uses one canonical `home-512` artwork variant for every
  breakpoint and device, with a stable, secret-free disk cache key
  (`<server>:cover-art:<coverArtId>:home-512`) derived only from server
  identity, cover id, and the fixed variant label. Because the key excludes
  the rotating auth token, salt, password, URL, and any live width/DPR/pixel
  size, a fresh auth token or a layout change no longer causes a cache miss
  and re-download.

### Security

- Cover-art cache keys, logs, and error messages never contain the
  authenticated URL, Subsonic token, salt, or password.

## 2026-08-09 - Fixed "Test Connection" bug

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
