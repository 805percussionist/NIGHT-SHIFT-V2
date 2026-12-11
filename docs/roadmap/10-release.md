# Release candidate, launch & maintenance

These packets are execution instructions and acceptance checks, not a claim of completion.

### R01 | Verify release metadata and channels
- **Depends:** B10
- **Owner:** Release owner
- **Deliverable:** Confirm title, listing scope, platform options, privacy claims and support contact with owner.
- **Accept when:** No unsupported features, hidden data flows or wrong package identity in public materials.

### R02 | Lock versioning and recovery policy
- **Depends:** B10,Q03
- **Owner:** Release owner
- **Deliverable:** Specify build version and migration/rollback behavior; secure private key handling.
- **Accept when:** Update and existing-save validation are reproducible and signing details stay private.

### R03 | Generate candidate store artifacts
- **Depends:** R01,R02,Q06
- **Owner:** Release owner
- **Deliverable:** Prepare actual build captures, description and signed package only within approval.
- **Accept when:** Signatures, checksum, ABI and repeatable export documented; shots are labeled with version.

### R04 | Run final fit and regression matrix
- **Depends:** R03,Q10,B08
- **Owner:** Release owner
- **Deliverable:** Test clean install, update, offline, pause/resume, first time flow, camera and full release scope.
- **Accept when:** No critical regressions; exact build tied to evidence and blockers.

### R05 | Audit license and privacy release obligations
- **Depends:** R01,R03,V09
- **Owner:** Release owner
- **Deliverable:** Verify third-party credits, rights, telemetry/data statements and no paid dependency by default.
- **Accept when:** Legal and distribution uncertainties resolved by owner before publishing.

### R06 | Complete final release sign-off
- **Depends:** R04,R05
- **Owner:** Release owner
- **Deliverable:** Record acceptance evidence and obtain explicit owner approval for any external submission.
- **Accept when:** No publishing occurs from build readiness alone.

### R07 | Publish through authorized channel
- **Depends:** R06
- **Owner:** Release owner
- **Deliverable:** Complete approved store or private distribution workflow; verify delivered package and version.
- **Accept when:** Never claim public availability before the platform confirms it.

### R08 | Check launch health and urgent defects
- **Depends:** R07
- **Owner:** Release owner
- **Deliverable:** Verify leading defects and crash reports only through approved systems and actionable evidence.
- **Accept when:** Sensitive details are left out of shared updates; prevent regressions or roll back if warranted.

### R09 | Triage post-launch backlog
- **Depends:** R08
- **Owner:** Release owner
- **Deliverable:** Separate urgent maintenance, deferred monetization and new content by verified value.
- **Accept when:** No surprise spend, exploitative mechanics or unapproved publication.

### R10 | Record release archive and handoff
- **Depends:** R08,R09
- **Owner:** Release owner
- **Deliverable:** Preserve verified commit, artifact checksums, tested rollback notes and successor milestone.
- **Accept when:** Another operator can reproduce the release state without private secrets in the repo.
