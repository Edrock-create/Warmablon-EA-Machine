# Reliability Register

## Known controls in v0.2.0

- Trading is disabled by default.
- Per-trade risk input is capped at 1%.
- Daily equity baseline is persisted in terminal global variables by account login and broker-server day.
- Daily loss guard blocks new entries after the threshold is reached.
- Order margin is calculated before submission, with a free-margin reserve.
- Broker order result codes are checked and logged.
- EMA/ATR signals use completed bars.
- Stop-loss and take-profit prices are supplied on entry.
- One open position per chart symbol is allowed.

## Known limitations

1. The daily loss guard blocks new entries but does not liquidate existing positions.
2. Terminal global variables can be manually deleted or lost if terminal data is reset; persistence is not a substitute for a broker-side risk limit.
3. Daily baseline is account-wide, but multiple EA instances can still have timing and operational interactions.
4. Risk sizing depends on broker-provided tick-value data; this must be validated per symbol, especially for CFDs and non-FX instruments.
5. A successful local CTrade method return is not proof of a filled trade; server retcodes are logged, but partial fills and subsequent position state need dedicated handling.
6. Stop/freeze levels and market conditions can change between pre-check and server execution.
7. No MQL5 compiler or MetaTrader Strategy Tester is available in this repository CI job.

## Release gates

- [ ] Compile cleanly in the target MetaEditor build.
- [ ] Pass automated repository safety tests.
- [ ] Validate volume and risk calculations against broker contract specifications.
- [ ] Test invalid quotes, missing history, wide spreads, market closure, rejected orders, and reconnects.
- [ ] Test daily loss persistence across terminal restarts and day rollover.
- [ ] Run multi-period, out-of-sample Strategy Tester evaluation with realistic costs.
- [ ] Complete a meaningful forward demo period and review logs.
- [ ] Independent risk review completed; all critical/high findings resolved.
- [ ] Explicit owner approval before enabling any live trading.

A green CI check does not mean the EA is compiled, profitable, or safe for live trading.
