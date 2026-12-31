# Development Guide

## Current baseline

Version: 0.2.0  
Platform: MetaTrader 5 / MQL5  
Strategy experiment: EMA crossover with ATR-based stop-loss and take-profit distances.

This is a research starter, not a validated trading strategy.

## Safety defaults

- `EnableTrading = false`: order submission is disabled by default.
- `RiskPerTradePercent = 0.25`: intended initial risk budget when explicitly enabled.
- `DailyLossLimitPercent = 2.0`: blocks new entries after the configured equity loss threshold is reached.
- One open position per symbol: the EA will not add another position while any position exists on the chart symbol.
- No martingale, grid recovery, or averaging down.

The daily equity baseline is stored in terminal global variables by account login and broker-server day, then restored after terminal restarts. If persistence fails, initialization fails closed. Terminal global variables can still be deleted or lost if terminal data is reset. The daily loss guard blocks new entries; it does not automatically close existing positions.

## Strategy outline

The starter checks completed candles for:
- Long signal: fast EMA crosses above slow EMA.
- Short signal: fast EMA crosses below slow EMA.
- Stop distance: ATR multiplied by the configured stop multiplier.
- Target distance: ATR multiplied by the configured target multiplier.

The initial defaults are EMA 20 / EMA 50 and ATR 14. These are test parameters only, not evidence of an edge.

## Installation

1. Open MetaTrader 5.
2. Open MetaEditor.
3. In the Data Folder, place `WarmablonEA.mq5` under `MQL5/Experts/WarmablonEA/`.
4. Compile the file in MetaEditor.
5. Attach the EA to a chart with `EnableTrading=false`.
6. Review the Experts and Journal logs.

## Validation checklist

- Confirm a clean compile in the target MetaTrader 5 build.
- Test multiple symbols, timeframes, and market regimes in Strategy Tester.
- Use realistic spread, commission, swap, and slippage assumptions.
- Review maximum drawdown, consecutive losses, trade count, exposure, and risk of ruin.
- Confirm position sizing against the broker's contract specifications and tick-value behavior.
- Forward-test on a demo account.
- Keep order submission disabled until the code and test results have been independently reviewed.

## Known limitations to address next

- Persist daily equity baseline across restarts.
- Add explicit session and trading-calendar filters.
- Improve broker-specific volume and stop-distance validation.
- Add structured trade/event logging and performance reporting.
- Add automated tests for risk calculations and signal conditions.
- Add a dedicated control panel and safe operational state reporting.

## Risk notice

Automated trading can lose money. Backtests and demo results do not guarantee future performance. This project is software for research and testing, not a promise of returns or a recommendation to trade.


See [Reliability Register](RELIABILITY_REGISTER.md) for known limitations and release gates, and [Workforce Review](WORKFORCE_REVIEW.md) for specialist review responsibilities.
