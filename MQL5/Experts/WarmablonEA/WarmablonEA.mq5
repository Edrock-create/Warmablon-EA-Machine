#property strict
#property version   "0.1.0"
#property description "Warmablon EA Machine - conservative EMA/ATR research starter"

#include <Trade/Trade.mqh>

input bool   EnableTrading            = false; // Safety lock: false by default
input ulong  MagicNumber              = 20261231;
input int    FastEMAPeriod             = 20;
input int    SlowEMAPeriod             = 50;
input int    ATRPeriod                 = 14;
input double StopLossATRMultiplier    = 2.0;
input double TakeProfitATRMultiplier  = 3.0;
input double RiskPerTradePercent      = 0.25;
input double DailyLossLimitPercent    = 2.0;
input int    MaximumSpreadPoints      = 30;
input bool   AllowLongTrades          = true;
input bool   AllowShortTrades         = true;

CTrade trade;
int fastHandle = INVALID_HANDLE;
int slowHandle = INVALID_HANDLE;
int atrHandle  = INVALID_HANDLE;
datetime lastBarTime = 0;
double dayStartingEquity = 0.0;
int currentDayKey = -1;

// Convert the current server date into a stable day key.
int GetDayKey()
{
   MqlDateTime parts;
   TimeToStruct(TimeCurrent(), parts);
   return parts.year * 1000 + parts.day_of_year;
}

void RefreshDailyEquityBaseline()
{
   int today = GetDayKey();
   if(today != currentDayKey)
   {
      currentDayKey = today;
      dayStartingEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   }
}

bool DailyLossLimitReached()
{
   RefreshDailyEquityBaseline();

   if(dayStartingEquity <= 0.0 || DailyLossLimitPercent <= 0.0)
      return false;

   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double lossPercent = 100.0 * (dayStartingEquity - equity) / dayStartingEquity;
   return (lossPercent >= DailyLossLimitPercent);
}

bool IsNewBar()
{
   datetime barTime = iTime(_Symbol, _Period, 0);
   if(barTime == 0 || barTime == lastBarTime)
      return false;

   lastBarTime = barTime;
   return true;
}

bool HasOpenPositionForSymbol()
{
   // Conservative rule: do not open another position if this symbol
   // already has any open position on the account.
   return PositionSelect(_Symbol);
}

double NormalizeVolume(double volume)
{
   double minimum = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maximum = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

   if(step <= 0.0)
      return 0.0;

   volume = MathFloor(volume / step) * step;
   volume = MathMin(volume, maximum);

   if(volume < minimum)
      return 0.0;

   int volumeDigits = 2;
   if(step >= 1.0) volumeDigits = 0;
   else if(step >= 0.1) volumeDigits = 1;
   else if(step >= 0.01) volumeDigits = 2;
   else if(step >= 0.001) volumeDigits = 3;
   else volumeDigits = 4;

   return NormalizeDouble(volume, volumeDigits);
}

double CalculateRiskBasedVolume(double stopDistance)
{
   if(stopDistance <= 0.0 || RiskPerTradePercent <= 0.0)
      return 0.0;

   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double riskMoney = equity * RiskPerTradePercent / 100.0;
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);

   if(riskMoney <= 0.0 || tickSize <= 0.0 || tickValue <= 0.0)
      return 0.0;

   double lossPerLot = (stopDistance / tickSize) * tickValue;
   if(lossPerLot <= 0.0)
      return 0.0;

   return NormalizeVolume(riskMoney / lossPerLot);
}

bool ReadSignalData(double &fastPrevious, double &fastCurrent,
                    double &slowPrevious, double &slowCurrent,
                    double &atrValue)
{
   double fastValues[2];
   double slowValues[2];
   double atrValues[1];

   // CopyBuffer returns the oldest requested value at index zero.
   if(CopyBuffer(fastHandle, 0, 1, 2, fastValues) != 2)
      return false;
   if(CopyBuffer(slowHandle, 0, 1, 2, slowValues) != 2)
      return false;
   if(CopyBuffer(atrHandle, 0, 1, 1, atrValues) != 1)
      return false;

   fastPrevious = fastValues[0];
   fastCurrent  = fastValues[1];
   slowPrevious = slowValues[0];
   slowCurrent  = slowValues[1];
   atrValue     = atrValues[0];

   return (atrValue > 0.0);
}

void EvaluateAndTrade()
{
   if(!EnableTrading)
      return;

   if(DailyLossLimitReached())
   {
      Print("Risk Guardian: daily equity loss limit reached. New entries blocked.");
      return;
   }

   if(HasOpenPositionForSymbol())
      return;

   MqlTick tick;
   if(!SymbolInfoTick(_Symbol, tick))
      return;

   double spreadPoints = (tick.ask - tick.bid) / _Point;
   if(spreadPoints > MaximumSpreadPoints)
      return;

   double fastPrev, fastNow, slowPrev, slowNow, atr;
   if(!ReadSignalData(fastPrev, fastNow, slowPrev, slowNow, atr))
      return;

   bool bullishCross = (fastPrev <= slowPrev && fastNow > slowNow);
   bool bearishCross = (fastPrev >= slowPrev && fastNow < slowNow);

   double stopDistance = atr * StopLossATRMultiplier;
   double targetDistance = atr * TakeProfitATRMultiplier;

   long brokerStopLevel = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
   double minimumStopDistance = (double)brokerStopLevel * _Point;
   if(stopDistance < minimumStopDistance || targetDistance < minimumStopDistance)
      return;

   double volume = CalculateRiskBasedVolume(stopDistance);
   if(volume <= 0.0)
   {
      Print("Risk Guardian: calculated volume is below broker minimum or invalid.");
      return;
   }

   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   trade.SetExpertMagicNumber(MagicNumber);
   trade.SetTypeFillingBySymbol(_Symbol);
   trade.SetDeviationInPoints(20);

   if(bullishCross && AllowLongTrades)
   {
      double sl = NormalizeDouble(tick.ask - stopDistance, digits);
      double tp = NormalizeDouble(tick.ask + targetDistance, digits);
      if(!trade.Buy(volume, _Symbol, 0.0, sl, tp, "Warmablon EMA bullish cross"))
         Print("Buy request failed: ", trade.ResultRetcodeDescription());
   }
   else if(bearishCross && AllowShortTrades)
   {
      double sl = NormalizeDouble(tick.bid + stopDistance, digits);
      double tp = NormalizeDouble(tick.bid - targetDistance, digits);
      if(!trade.Sell(volume, _Symbol, 0.0, sl, tp, "Warmablon EMA bearish cross"))
         Print("Sell request failed: ", trade.ResultRetcodeDescription());
   }
}

int OnInit()
{
   if(FastEMAPeriod <= 0 || SlowEMAPeriod <= 0 ||
      FastEMAPeriod >= SlowEMAPeriod || ATRPeriod <= 0 ||
      StopLossATRMultiplier <= 0.0 || TakeProfitATRMultiplier <= 0.0 ||
      RiskPerTradePercent <= 0.0 || RiskPerTradePercent > 1.0)
   {
      Print("Invalid inputs. Check EMA periods, ATR settings, and risk (0-1%).");
      return INIT_PARAMETERS_INCORRECT;
   }

   fastHandle = iMA(_Symbol, _Period, FastEMAPeriod, 0, MODE_EMA, PRICE_CLOSE);
   slowHandle = iMA(_Symbol, _Period, SlowEMAPeriod, 0, MODE_EMA, PRICE_CLOSE);
   atrHandle  = iATR(_Symbol, _Period, ATRPeriod);

   if(fastHandle == INVALID_HANDLE || slowHandle == INVALID_HANDLE ||
      atrHandle == INVALID_HANDLE)
   {
      Print("Failed to create indicator handles.");
      return INIT_FAILED;
   }

   trade.SetExpertMagicNumber(MagicNumber);
   trade.SetTypeFillingBySymbol(_Symbol);
   RefreshDailyEquityBaseline();

   Print("Warmablon EA Machine v0.1.0 initialized. Trading enabled: ",
         (EnableTrading ? "YES" : "NO - SAFETY LOCK ACTIVE"));
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   if(fastHandle != INVALID_HANDLE) IndicatorRelease(fastHandle);
   if(slowHandle != INVALID_HANDLE) IndicatorRelease(slowHandle);
   if(atrHandle  != INVALID_HANDLE) IndicatorRelease(atrHandle);
}

void OnTick()
{
   if(!IsNewBar())
      return;

   EvaluateAndTrade();
}
