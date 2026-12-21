# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Changed

- Weekly security rebuilds publish patch images (for example `v1.3.1`) as registry tags only, with no git tag or GitHub release. Their package changes are in the workflow run summary. Manual releases are always `vX.Y.0`.

## [1.3.0] - 2026-12-15

### Changed

- FreeRADIUS is upgraded from 3.0.27 to 3.2.11, which includes upstream EAP and security fixes. The image is now based on the official FreeRADIUS image (Alpine 3.24), and Renovate proposes its updates.
- Note (added after release): FreeRADIUS 3.2 drops Access-Requests that have no Message-Authenticator, so the NAS times out. In pfSense, leave "Disable Message Authenticator" unchecked.

### Fixed

- User names are matched without regard to case, so `User@Example.com` and `user@example.com` log in the same way (updated freeradius-oauth2-perl).

## [1.2.0] - 2026-12-15

### Changed

- The image is based on Alpine 3.25 instead of an unversioned `alpine:latest`, and Renovate now proposes base image updates.
- Each release also publishes floating tags for its major and minor version (for example `v1` and `v1.2`) next to `latest`. Builds of `master` are published only as `master`.

### Security

- The newest release is rebuilt every week. When Alpine packages changed, a patch release is published automatically and listed on the GitHub releases page, not in this file.
- Images are scanned for vulnerabilities: pull requests fail on fixable high or critical issues, and published builds report to the repository Security tab.
