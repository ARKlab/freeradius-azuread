# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Changed

- The image is based on Alpine 3.25 instead of an unversioned `alpine:latest`, and Renovate now proposes base image updates.
- The `latest` tag now follows the newest `master` build. Before, it moved only on releases and still pointed to v1.1.2 (Alpine 3.20, end of life).

### Security

- The image is rebuilt every week so Alpine package security fixes reach `latest`.
- Images are scanned for vulnerabilities: pull requests fail on fixable high or critical issues, and published builds report to the repository Security tab.
