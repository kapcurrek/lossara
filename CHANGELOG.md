# Changelog

All notable changes to Lossara are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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
