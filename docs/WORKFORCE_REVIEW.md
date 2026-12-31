# Warmablon EA Machine — Workforce Review

## Purpose

Coordinate specialist review of the EA before any live-account use. These are assigned review responsibilities and work packages; they do not imply that separate agents or people have logged in, executed work, or approved the code.

## Review assignments

| Workforce role | Review responsibility | Required evidence |
|---|---|---|
| Warmablon Core | Coordinate architecture and acceptance criteria | Approved system design and release checklist |
| Warmatudent | Research the EMA/ATR strategy assumptions and alternative hypotheses | Research note; no profitability claims without evidence |
| Warmavex | Adversarial safety review; identify bypasses, unsafe defaults, and failure modes | Risk findings with severity and reproducible cases |
| Researchers | Examine market microstructure, costs, and strategy robustness | Source-backed research and test hypotheses |
| Investigators | Challenge overfitting and test edge cases | Independent challenge report |
| Database Architect | Design durable trade, decision, and event records | Data schema and recovery plan |
| Infrastructure Guardian | Review terminal uptime, VPS, clock, reconnect, and fail-safe behavior | Operational failure-mode checklist |
| Integration Specialist | Validate MT5 terminal, broker symbol settings, filling modes, volume steps, and trade permissions | Broker compatibility matrix |
| Experience Designer | Design clear status, lock, and risk visibility | Control-centre requirements |
| Knowledge Steward | Maintain setup, testing, release, and incident documentation | Reviewed operator guide |
| Performance Analysts | Define out-of-sample and forward-demo evaluation | Reproducible test report with drawdown and cost assumptions |

## Current review status

- EA v0.2.0: implementation updated; MetaEditor compilation not yet verified.
- Automated safety-contract tests: added; GitHub Actions result pending first run.
- Strategy validity: unproven.
- Demo forward test: not started.
- Live execution: prohibited until all release gates are met.

## Review protocol

1. Each specialist review must identify the exact file/version examined.
2. Findings must include severity, evidence, reproduction steps, and a proposed correction.
3. No reviewer may mark a risk as resolved without a regression test or documented verification.
4. Disagreements are recorded rather than silently discarded.
5. Only Warmablon Core can assemble the release recommendation; live enablement remains a separate explicit decision by the owner.

## External execution boundary

The GitHub connection can create files, issues, and pull requests. It does not itself instantiate the named Warmablon workforce roles as independent agents. Actual specialist execution requires those agents or people to be connected through their own supported integrations or GitHub identities.
