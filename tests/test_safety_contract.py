from pathlib import Path
import re
import unittest

EA = Path("MQL5/Experts/WarmablonEA/WarmablonEA.mq5").read_text(encoding="utf-8")


class EASafetyContractTests(unittest.TestCase):
    def test_live_trading_is_disabled_by_default(self):
        self.assertRegex(EA, r"input\s+bool\s+EnableTrading\s*=\s*false")

    def test_position_risk_is_capped_at_one_percent(self):
        self.assertRegex(EA, r"RiskPerTradePercent\s*>\s*1\.0")
        self.assertRegex(EA, r"RiskPerTradePercent\s*<=\s*0\.0")

    def test_daily_loss_guard_is_mandatory_and_persistent(self):
        self.assertIn("DailyLossLimitReached()", EA)
        self.assertIn("GlobalVariableSet(dailyEquityKey", EA)
        self.assertIn("GlobalVariableGet(dailyEquityKey)", EA)
        self.assertIn("GlobalVariablesFlush()", EA)

    def test_daily_loss_guard_fails_closed_without_baseline(self):
        self.assertIn("daily equity baseline unavailable; new entries blocked.", EA)
        self.assertRegex(
            EA,
            r"if\s*\(dayStartingEquity\s*<=\s*0\.0\)\s*\{[^}]*return true;",
        )

    def test_margin_is_checked_before_order_submission(self):
        self.assertIn("OrderCalcMargin(", EA)
        self.assertIn("MarginIsSufficient(ORDER_TYPE_BUY", EA)
        self.assertIn("MarginIsSufficient(ORDER_TYPE_SELL", EA)

    def test_both_entry_sides_have_stop_loss_and_take_profit(self):
        self.assertRegex(EA, r"trade\.Buy\(volume,\s*_Symbol,\s*0\.0,\s*sl,\s*tp")
        self.assertRegex(EA, r"trade\.Sell\(volume,\s*_Symbol,\s*0\.0,\s*sl,\s*tp")

    def test_order_server_result_is_checked(self):
        self.assertIn("TRADE_RETCODE_DONE", EA)
        self.assertIn("TRADE_RETCODE_PLACED", EA)
        self.assertIn("LogTradeResult", EA)

    def test_no_martingale_or_grid_implementation(self):
        forbidden = ("martingale", "grid recovery", "averaging down")
        source = EA.lower()
        for term in forbidden:
            self.assertNotIn(term, source)


if __name__ == "__main__":
    unittest.main()
