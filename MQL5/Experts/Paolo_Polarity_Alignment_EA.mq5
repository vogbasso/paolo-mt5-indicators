//+------------------------------------------------------------------+
//|                                Paolo_Polarity_Alignment_EA.mq5   |
//|                   Copyright 2026, Vogel Sessien Paolo BASSO     |
//|                     https://www.mql5.com/en/users/vogelpaolo     |
//+------------------------------------------------------------------+
#property copyright "Vogel Sessien Paolo BASSO"
#property link      "https://www.mql5.com/en/users/vogelpaolo"
#property version   "1.00"

#include <Trade/Trade.mqh>
#include <Trade/PositionInfo.mqh>
#include <Trade/OrderInfo.mqh>
#include <Trade/HistoryOrderInfo.mqh>
#include <Paolo/PolarityAlignmentEngine.mqh>

//+------------------------------------------------------------------+
//| EA Enums                                                         |
//+------------------------------------------------------------------+
enum ENUM_EA_RISK_MODE
{
   RISK_FIXED_AMOUNT = 0, // Montant fixe / Fixed amount (Devise compte / Account currency)
   RISK_PERCENT      = 1  // % du solde / % of balance
};

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "=== 1. Moyennes Mobiles / Moving Averages ==="
input int                InpFast                = 5;            // MM Rapide Entrée / Fast Entry MA (5)
input int                InpSignal              = 20;           // MM Signal & Polarité / Signal & Polarity MA (20)
input int                InpMA1                 = 80;           // Période MM 1 / MA 1 Period (80)
input int                InpMA2                 = 320;          // Période MM 2 / MA 2 Period (320)
input int                InpMA3                 = 1280;         // Période MM 3 / MA 3 Period (1280)
input int                InpMA4                 = 5120;         // Période MM 4 / MA 4 Period (5120)
input int                InpFilterMA            = 81920;        // Période Filtre Polarité / Filter MA (81920)
input int                InpCloudMA             = 20480;        // MM du cloud hybride / Hybrid cloud MA (20480)
input int                InpHybridSlope         = 1280;         // Pente MM5120 sur N bougies / MA5120 slope bars (1280)
input ENUM_FILTER_MODE   InpFilterMode          = FILTER_AUTO;  // Filtre MM81920 / Macro Trend Lock Mode

input group "=== 2. Stratégie & Signaux POL / POL Strategy ==="
input bool               InpEnablePOL1A         = true;         // [✔] Activer POL1-A / Enable POL1-A
input bool               InpEnablePOL1B         = true;         // [✔] Activer POL1-B / Enable POL1-B
input bool               InpEnablePOL2          = true;         // [✔] Activer POL2 / Enable POL2
input ENUM_TRADE_DIR     InpDirectionPOL        = DIR_BOTH;     // Direction autorisée / Allowed Direction
input double             InpMinSLPercent        = 0.15;         // Distance SL min (% du prix) / Min SL Dist (%)
input bool               InpCloseOnPolarity     = false;        // [ ] Clôturer au changement de polarité / Close on polarity flip
input int                InpMaxSlipPoints       = 50;           // Glissement max entrée directe (points) / Max slip for market entry

input group "=== 3. Gestion du Risque & Lots / Risk & Money Management ==="
input ulong              InpMagicNumber         = 20261218;     // Magic Number
input ENUM_EA_RISK_MODE  InpRiskMode            = RISK_FIXED_AMOUNT; // Mode de risque / Risk Mode
input double             InpRiskPOL1A           = 25.0;         // Risque POL1-A (Devise ou %) / POL1-A Risk
input double             InpRiskPOL1B           = 12.5;         // Risque POL1-B (Devise ou %) / POL1-B Risk
input double             InpRiskPOL2            = 25.0;         // Risque POL2 (Devise ou %) / POL2 Risk

input group "=== 4. Filtres & Sécurités / Safeguards ==="
input int                InpMaxSpreadPoints     = 0;            // Spread max autorisé (points, 0 = illimité) / Max spread
input int                InpMaxOpenTrades       = 2;            // Positions simultanées max / Max open positions
input double             InpMaxDailyLoss        = 0.0;          // Perte max par jour (0 = désactivé) / Max daily loss

input group "=== 5. Affichage & Télémetrie / Telemetry & HUD ==="
input bool               InpShowPanel           = true;         // [✔] Afficher panneau Commentaire / Show Comment HUD
input bool               InpShowOnChart         = false;        // [ ] Tracer objets sur le graphique / Draw chart objects

input group "=== 6. Alertes / Notifications ==="
input bool               InpAlerts              = false;        // Alertes sonores & pop-up / Sound & pop-up alerts
input bool               InpPush                = false;        // Notifications push mobiles / Push notifications

input group "=== 7. Debug & Export ==="
input bool               InpDebugExport         = false;        // Exporter signaux dans PPA_EA_signals.csv / Export signals

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
CTrade            m_trade;
CPositionInfo     m_pos;
COrderInfo        m_ord;
CHistoryOrderInfo m_histOrd;

int               h_fast, h_sig, h_ma1, h_ma2, h_ma3, h_ma4, h_filt, h_mid;
FullState         g_state;
PPA_Params        g_params;

datetime          g_lastProcessedBarTime = 0;
datetime          g_currentPolarityID    = 0;
datetime          g_lastDayTracked       = 0;

int               g_debugFileHandle      = INVALID_HANDLE;
const string      OBJ_PREFIX             = "PPAEA_";

// Memory of traded setups per polarity ID
datetime          g_tradedP1A_PolarityID = 0;
datetime          g_tradedP1B_PolarityID = 0;
datetime          g_tradedP2_PolarityID  = 0;

// Tracking open positions to detect closures
struct TrackedPosition
{
   ulong    ticket;
   int      type;       // 1=POL1A, 2=POL1B, 3=POL2
   int      dir;        // +1 buy, -1 sell
   double   openPrice;
   double   slPrice;
   double   volume;
   datetime openTime;
};
TrackedPosition   g_trackedPos[];

//+------------------------------------------------------------------+
//| Forward Declarations                                             |
//+------------------------------------------------------------------+
void     ProcessBar(datetime barT, double bOpen, double bHigh, double bLow, double bClose, int bIdx,
                    double mF, double mS, double v1, double v2, double v3, double v4,
                    double cMid, double cFilt, double v4Prior,
                    double v1_p, double v2_p, double v3_p, double v4_p,
                    bool filtAct, bool hasHist, bool cCopied, bool slCopied, bool isLive);
void     RebuildHistory();
void     CheckOpenPositionsClosures();
void     ManagePendingOrders(const PPA_Events &ev);
void     HandleArmedSignal(const PPA_ArmedSignal &arm);
void     CancelPendingOrdersByType(int subType);
void     CancelAllPendingOrders();
void     ClosePositionsOnPolarity();
double   ComputeLotSize(int subType, double entryPrice, double slPrice);
double   GetDailyLoss();
bool     IsDailyLossExceeded();
void     UpdateHUD();
void     ExportSignalEA(const string action, datetime t, int type, int dir, double entryP, double slP, double exitP, double rVal);
void     SendEANotification(const string text);

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   m_trade.SetExpertMagicNumber(InpMagicNumber);
   m_trade.SetTypeFillingBySymbol(_Symbol);

   // Configure engine parameters
   g_params.fast           = InpFast;
   g_params.signal         = InpSignal;
   g_params.ma1            = InpMA1;
   g_params.ma2            = InpMA2;
   g_params.ma3            = InpMA3;
   g_params.ma4            = InpMA4;
   g_params.filterMA       = InpFilterMA;
   g_params.cloudMA        = InpCloudMA;
   g_params.hybridSlope    = InpHybridSlope;
   g_params.showPOL        = true;
   g_params.directionPOL   = InpDirectionPOL;
   g_params.filterMode     = InpFilterMode;
   g_params.enablePOL1A    = InpEnablePOL1A;
   g_params.enablePOL1B    = InpEnablePOL1B;
   g_params.enablePOL2     = InpEnablePOL2;
   g_params.minSLPercent   = InpMinSLPercent;
   g_params.showAliRibbon  = false;
   g_params.showAliSignals = false;
   g_params.directionALI   = DIR_BOTH;

   ZeroMemory(g_state);

   h_fast = iMA(_Symbol, _Period, InpFast,     0, MODE_SMA, PRICE_CLOSE);
   h_sig  = iMA(_Symbol, _Period, InpSignal,   0, MODE_SMA, PRICE_CLOSE);
   h_ma1  = iMA(_Symbol, _Period, InpMA1,      0, MODE_SMA, PRICE_CLOSE);
   h_ma2  = iMA(_Symbol, _Period, InpMA2,      0, MODE_SMA, PRICE_CLOSE);
   h_ma3  = iMA(_Symbol, _Period, InpMA3,      0, MODE_SMA, PRICE_CLOSE);
   h_ma4  = iMA(_Symbol, _Period, InpMA4,      0, MODE_SMA, PRICE_CLOSE);
   h_filt = iMA(_Symbol, _Period, InpFilterMA, 0, MODE_SMA, PRICE_CLOSE);
   h_mid  = iMA(_Symbol, _Period, InpCloudMA,  0, MODE_SMA, PRICE_CLOSE);

   if(h_fast == INVALID_HANDLE || h_sig == INVALID_HANDLE || h_ma1 == INVALID_HANDLE ||
      h_ma2 == INVALID_HANDLE || h_ma3 == INVALID_HANDLE || h_ma4 == INVALID_HANDLE ||
      h_filt == INVALID_HANDLE || h_mid == INVALID_HANDLE)
   {
      Print("[PPA EA] Erreur d'initialisation des handles MA.");
      return INIT_FAILED;
   }

   if(InpDebugExport)
   {
      g_debugFileHandle = FileOpen("PPA_EA_signals.csv", FILE_WRITE|FILE_CSV|FILE_ANSI, ',');
      if(g_debugFileHandle != INVALID_HANDLE)
         FileWrite(g_debugFileHandle, "Time", "Action", "Type", "Direction", "EntryPrice", "SLPrice", "ExitPrice", "R");
   }

   RebuildHistory();
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   if(g_debugFileHandle != INVALID_HANDLE)
   {
      FileClose(g_debugFileHandle);
      g_debugFileHandle = INVALID_HANDLE;
   }

   IndicatorRelease(h_fast);
   IndicatorRelease(h_sig);
   IndicatorRelease(h_ma1);
   IndicatorRelease(h_ma2);
   IndicatorRelease(h_ma3);
   IndicatorRelease(h_ma4);
   IndicatorRelease(h_filt);
   IndicatorRelease(h_mid);

   Comment("");
   ObjectsDeleteAll(0, OBJ_PREFIX);
}

//+------------------------------------------------------------------+
//| Rebuild state on past closed bars                                |
//+------------------------------------------------------------------+
void RebuildHistory()
{
   int total = iBars(_Symbol, _Period);
   int maxMA = MathMax(MathMax(InpMA1, InpMA2), MathMax(InpMA3, InpMA4));
   if(total < maxMA + 20) return;

   int barsToProcess = total - 1; // All closed bars
   if(barsToProcess <= 0) return;

   MqlRates rates[];
   ArraySetAsSeries(rates, false);
   if(CopyRates(_Symbol, _Period, 0, barsToProcess + 1, rates) < barsToProcess) return;

   double mF[], mS[], a1[], a2[], a3[], a4[], mFilt[], mMid[], a4x[];
   ArraySetAsSeries(mF, false);
   ArraySetAsSeries(mS, false);
   ArraySetAsSeries(a1, false);
   ArraySetAsSeries(a2, false);
   ArraySetAsSeries(a3, false);
   ArraySetAsSeries(a4, false);
   ArraySetAsSeries(mFilt, false);
   ArraySetAsSeries(mMid, false);
   ArraySetAsSeries(a4x, false);

   CopyBuffer(h_fast, 0, 0, barsToProcess + 1, mF);
   CopyBuffer(h_sig,  0, 0, barsToProcess + 1, mS);
   CopyBuffer(h_ma1,  0, 0, barsToProcess + 1, a1);
   CopyBuffer(h_ma2,  0, 0, barsToProcess + 1, a2);
   CopyBuffer(h_ma3,  0, 0, barsToProcess + 1, a3);
   CopyBuffer(h_ma4,  0, 0, barsToProcess + 1, a4);

   bool hasHistory = (total >= InpFilterMA + 10);
   bool filtCopied = false;
   if(hasHistory && CopyBuffer(h_filt, 0, 0, barsToProcess + 1, mFilt) == barsToProcess + 1)
      filtCopied = true;

   bool midCopied = false;
   int base_x = 0;
   if(hasHistory && CopyBuffer(h_mid, 0, 0, barsToProcess + 1, mMid) == barsToProcess + 1)
   {
      int ext = MathMin(total, barsToProcess + 1 + InpHybridSlope);
      if(CopyBuffer(h_ma4, 0, 0, ext, a4x) == ext)
      {
         base_x = total - ext;
         midCopied = true;
      }
   }

   bool filterActive = (InpFilterMode == FILTER_ON || (InpFilterMode == FILTER_AUTO && _Period == PERIOD_M1));

   ZeroMemory(g_state);
   g_currentPolarityID = 0;

   for(int i = 0; i < barsToProcess; i++)
   {
      if(i < maxMA - 1) continue;

      int k_prev = (i > 0) ? (i - 1) : 0;
      double fV = (filtCopied && ArraySize(mFilt) > i) ? mFilt[i] : 0.0;
      double midV = (midCopied && ArraySize(mMid) > i) ? mMid[i] : 0.0;
      int kx = i - base_x;
      double v4Slope = (midCopied && kx - InpHybridSlope >= 0 && ArraySize(a4x) > kx - InpHybridSlope) ? a4x[kx - InpHybridSlope] : 0.0;
      bool slCopied = (midCopied && kx - InpHybridSlope >= 0);

      ProcessBar(rates[i].time, rates[i].open, rates[i].high, rates[i].low, rates[i].close, i,
                 mF[i], mS[i], a1[i], a2[i], a3[i], a4[i],
                 midV, fV, v4Slope,
                 a1[k_prev], a2[k_prev], a3[k_prev], a4[k_prev],
                 filterActive, hasHistory, midCopied, slCopied, false);
   }

   if(barsToProcess > 0)
      g_lastProcessedBarTime = rates[barsToProcess - 1].time;
}

//+------------------------------------------------------------------+
//| Step computation per bar                                         |
//+------------------------------------------------------------------+
void ProcessBar(datetime barT, double bOpen, double bHigh, double bLow, double bClose, int bIdx,
                double mF, double mS, double v1, double v2, double v3, double v4,
                double cMid, double cFilt, double v4Prior,
                double v1_p, double v2_p, double v3_p, double v4_p,
                bool filtAct, bool hasHist, bool cCopied, bool slCopied, bool isLive)
{
   PPA_Bar b;
   b.time             = barT;
   b.open             = bOpen;
   b.high             = bHigh;
   b.low              = bLow;
   b.close            = bClose;
   b.barIndex         = bIdx;
   b.maFast           = mF;
   b.maSig            = mS;
   b.ma1              = v1;
   b.ma2              = v2;
   b.ma3              = v3;
   b.ma4              = v4;
   b.maCloud          = cMid;
   b.maFilt           = cFilt;
   b.ma4SlopePrior    = v4Prior;
   b.ma1_p            = v1_p;
   b.ma2_p            = v2_p;
   b.ma3_p            = v3_p;
   b.ma4_p            = v4_p;
   b.filterActive     = filtAct;
   b.hasEnoughHistory = hasHist;
   b.cloudCopied      = cCopied;
   b.slopeCopied      = slCopied;

   PPA_Events ev;
   PPA_Step(g_params, b, g_state, ev);

   if(ev.polarityFlip)
   {
      g_currentPolarityID = barT;
      if(isLive)
      {
         string polMsg = StringFormat("[PPA EA] Inversion Polarité: %s", (ev.newPolarity == 1 ? "ACHAT" : "VENTE"));
         Print(polMsg);
         SendEANotification(polMsg);

         if(InpCloseOnPolarity)
            ClosePositionsOnPolarity();
      }
   }
   else if(g_currentPolarityID == 0 && g_state.polState != 0)
   {
      g_currentPolarityID = barT;
   }

   if(ev.macroUnlockDir != 0 && isLive)
   {
      string unlMsg = StringFormat("[PPA EA] Déverrouillage macro: %s", (ev.macroUnlockDir == 1 ? "ACHAT" : "VENTE"));
      Print(unlMsg);
      SendEANotification(unlMsg);
   }

   if(isLive)
      ManagePendingOrders(ev);
}

//+------------------------------------------------------------------+
//| Manage pending orders and trigger checks                         |
//+------------------------------------------------------------------+
void ManagePendingOrders(const PPA_Events &ev)
{
   // 1. Check cancellations
   if(ev.cancelWaitE1)
   {
      CancelPendingOrdersByType(1); // POL1-A
      CancelPendingOrdersByType(2); // POL1-B
   }
   if(ev.cancelWaitD2)
   {
      CancelPendingOrdersByType(3); // POL2
   }
   if(ev.polarityFlip || !g_state.macroUnlocked)
   {
      CancelAllPendingOrders();
   }

   // 2. Daily Loss check
   if(IsDailyLossExceeded())
   {
      CancelAllPendingOrders();
      return;
   }

   // 3. Max open trades limit
   int openCount = 0;
   for(int p = PositionsTotal() - 1; p >= 0; p--)
   {
      if(m_pos.SelectByIndex(p))
      {
         if(m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber)
            openCount++;
      }
   }
   if(openCount >= InpMaxOpenTrades)
   {
      CancelAllPendingOrders();
      return;
   }

   // 4. Spread filter
   if(InpMaxSpreadPoints > 0)
   {
      long spread = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
      if(spread > InpMaxSpreadPoints)
      {
         PrintFormat("[PPA EA] Spread actuel (%d) dépasse le maximum (%d). Ordres suspendus.", spread, InpMaxSpreadPoints);
         return;
      }
   }

   // 5. Place or update armed pending orders
   for(int i = 0; i < ev.numArmed; i++)
   {
      HandleArmedSignal(ev.armed[i]);
   }
}

//+------------------------------------------------------------------+
//| Handle individual armed signal                                   |
//+------------------------------------------------------------------+
void HandleArmedSignal(const PPA_ArmedSignal &arm)
{
   int type = arm.type; // 1=POL1A, 2=POL1B, 3=POL2
   if(type < 1 || type > 3) return;

   // Check if this setup type was already traded in the current polarity regime
   if(type == 1 && g_tradedP1A_PolarityID == g_currentPolarityID) return;
   if(type == 2 && g_tradedP1B_PolarityID == g_currentPolarityID) return;
   if(type == 3 && g_tradedP2_PolarityID  == g_currentPolarityID) return;

   string expectedComment = StringFormat("PPA %s %lld", (type == 1 ? "POL1A" : (type == 2 ? "POL1B" : "POL2")), (long)g_currentPolarityID);

   // Check if an order or open position already exists with this comment
   for(int p = PositionsTotal() - 1; p >= 0; p--)
   {
      if(m_pos.SelectByIndex(p))
      {
         if(m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber && m_pos.Comment() == expectedComment)
            return;
      }
   }

   for(int o = OrdersTotal() - 1; o >= 0; o--)
   {
      if(m_ord.SelectByIndex(o))
      {
         if(m_ord.Symbol() == _Symbol && m_ord.Magic() == InpMagicNumber && m_ord.Comment() == expectedComment)
         {
            // Pending order already active at this level
            return;
         }
      }
   }

   double targetPrice = NormalizeDouble(arm.level, _Digits);
   double slPrice     = NormalizeDouble(arm.slPrice, _Digits);
   double ask         = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid         = SymbolInfoDouble(_Symbol, SYMBOL_BID);

   double lotSize = ComputeLotSize(type, targetPrice, slPrice);
   if(lotSize <= 0.0) return;

   // Check if price already broke past the level
   bool alreadyPassed = (arm.dir == 1) ? (ask >= targetPrice) : (bid <= targetPrice);
   if(alreadyPassed)
   {
      double diffPoints = (arm.dir == 1) ? ((ask - targetPrice) / _Point) : ((targetPrice - bid) / _Point);
      if(diffPoints <= InpMaxSlipPoints)
      {
         // Enter at market
         bool success = false;
         if(arm.dir == 1)
            success = m_trade.Buy(lotSize, _Symbol, ask, slPrice, 0.0, expectedComment);
         else
            success = m_trade.Sell(lotSize, _Symbol, bid, slPrice, 0.0, expectedComment);

         if(success)
         {
            if(type == 1) g_tradedP1A_PolarityID = g_currentPolarityID;
            if(type == 2) g_tradedP1B_PolarityID = g_currentPolarityID;
            if(type == 3) g_tradedP2_PolarityID  = g_currentPolarityID;

            string msg = StringFormat("[PPA EA] Entrée Marché %s %s @ %.5f, SL: %.5f, Lot: %.2f",
                                      (type == 1 ? "POL1-A" : (type == 2 ? "POL1-B" : "POL2")),
                                      (arm.dir == 1 ? "BUY" : "SELL"), (arm.dir == 1 ? ask : bid), slPrice, lotSize);
            Print(msg);
            SendEANotification(msg);
            ExportSignalEA("ENTRY", TimeCurrent(), type, arm.dir, (arm.dir == 1 ? ask : bid), slPrice, 0.0, 0.0);
         }
         else
         {
            PrintFormat("[PPA EA] Échec entrée marché: %s, code: %d", m_trade.ResultRetcodeDescription(), m_trade.ResultRetcode());
         }
      }
      return;
   }

   // Place Stop Pending Order
   ENUM_ORDER_TYPE ordType = (arm.dir == 1) ? ORDER_TYPE_BUY_STOP : ORDER_TYPE_SELL_STOP;
   bool res = m_trade.OrderOpen(_Symbol, ordType, lotSize, 0.0, targetPrice, slPrice, 0.0, ORDER_TIME_GTC, 0, expectedComment);
   if(res)
   {
      string msg = StringFormat("[PPA EA] Ordre Stop Placé: %s %s @ %.5f, SL: %.5f, Lot: %.2f",
                                (type == 1 ? "POL1-A" : (type == 2 ? "POL1-B" : "POL2")),
                                (arm.dir == 1 ? "BUY_STOP" : "SELL_STOP"), targetPrice, slPrice, lotSize);
      Print(msg);
      SendEANotification(msg);
   }
   else
   {
      PrintFormat("[PPA EA] Échec placement ordre stop: %s, code: %d", m_trade.ResultRetcodeDescription(), m_trade.ResultRetcode());
   }
}

//+------------------------------------------------------------------+
//| Lot size computation based on monetary or percent risk           |
//+------------------------------------------------------------------+
double ComputeLotSize(int subType, double entryPrice, double slPrice)
{
   double dist = MathAbs(entryPrice - slPrice);
   if(dist <= 0.0) return 0.0;

   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   if(tickSize <= 0.0 || tickValue <= 0.0)
   {
      Print("[PPA EA] Valeurs TICK_SIZE ou TICK_VALUE invalides.");
      return 0.0;
   }

   double targetRisk = 0.0;
   double riskSetting = (subType == 1 ? InpRiskPOL1A : (subType == 2 ? InpRiskPOL1B : InpRiskPOL2));

   if(InpRiskMode == RISK_FIXED_AMOUNT)
      targetRisk = riskSetting;
   else
      targetRisk = AccountInfoDouble(ACCOUNT_BALANCE) * (riskSetting / 100.0);

   if(targetRisk <= 0.0) return 0.0;

   double lossPerLot = (dist / tickSize) * tickValue;
   if(lossPerLot <= 0.0) return 0.0;

   double rawLots = targetRisk / lossPerLot;

   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double minLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);

   if(lotStep <= 0.0) lotStep = 0.01;

   double lots = MathFloor(rawLots / lotStep) * lotStep;

   if(lots < minLot)
   {
      PrintFormat("[PPA EA] Risque requis donne un volume de %.4f lot(s), inférieur au minimum permis (%.4f). Ordre ignoré.", rawLots, minLot);
      return 0.0;
   }
   if(lots > maxLot) lots = maxLot;

   return NormalizeDouble(lots, 2);
}

//+------------------------------------------------------------------+
//| Cancel Pending Orders by subtype                                 |
//+------------------------------------------------------------------+
void CancelPendingOrdersByType(int subType)
{
   string needle = StringFormat("PPA %s", (subType == 1 ? "POL1A" : (subType == 2 ? "POL1B" : "POL2")));

   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      if(m_ord.SelectByIndex(i))
      {
         if(m_ord.Symbol() == _Symbol && m_ord.Magic() == InpMagicNumber)
         {
            if(StringFind(m_ord.Comment(), needle) >= 0)
            {
               ulong ticket = m_ord.Ticket();
               if(m_trade.OrderDelete(ticket))
               {
                  string msg = StringFormat("[PPA EA] Ordre en attente #%lld (%s) annulé.", ticket, needle);
                  Print(msg);
                  SendEANotification(msg);
               }
            }
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Cancel all pending orders for this EA                            |
//+------------------------------------------------------------------+
void CancelAllPendingOrders()
{
   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      if(m_ord.SelectByIndex(i))
      {
         if(m_ord.Symbol() == _Symbol && m_ord.Magic() == InpMagicNumber)
         {
            ulong ticket = m_ord.Ticket();
            if(m_trade.OrderDelete(ticket))
            {
               string msg = StringFormat("[PPA EA] Ordre #%lld annulé (annulation globale).", ticket);
               Print(msg);
               SendEANotification(msg);
            }
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Close all EA positions on polarity flip                          |
//+------------------------------------------------------------------+
void ClosePositionsOnPolarity()
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      if(m_pos.SelectByIndex(i))
      {
         if(m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber)
         {
            ulong ticket = m_pos.Ticket();
            if(m_trade.PositionClose(ticket))
            {
               string msg = StringFormat("[PPA EA] Position #%lld clôturée sur changement de polarité.", ticket);
               Print(msg);
               SendEANotification(msg);
            }
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Daily Loss computation                                           |
//+------------------------------------------------------------------+
double GetDailyLoss()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   dt.hour = 0; dt.min = 0; dt.sec = 0;
   datetime startOfDay = StructToTime(dt);

   double dailyClosedPL = 0.0;
   if(HistorySelect(startOfDay, TimeCurrent()))
   {
      int deals = HistoryDealsTotal();
      for(int i = 0; i < deals; i++)
      {
         ulong dealTicket = HistoryDealGetTicket(i);
         if(dealTicket > 0)
         {
            if(HistoryDealGetString(dealTicket, DEAL_SYMBOL) == _Symbol &&
               HistoryDealGetInteger(dealTicket, DEAL_MAGIC) == InpMagicNumber)
            {
               dailyClosedPL += HistoryDealGetDouble(dealTicket, DEAL_PROFIT);
               dailyClosedPL += HistoryDealGetDouble(dealTicket, DEAL_SWAP);
               dailyClosedPL += HistoryDealGetDouble(dealTicket, DEAL_COMMISSION);
            }
         }
      }
   }

   double floatingPL = 0.0;
   for(int p = PositionsTotal() - 1; p >= 0; p--)
   {
      if(m_pos.SelectByIndex(p))
      {
         if(m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber)
            floatingPL += m_pos.Profit();
      }
   }

   return -(dailyClosedPL + floatingPL);
}

bool IsDailyLossExceeded()
{
   if(InpMaxDailyLoss <= 0.0) return false;
   double loss = GetDailyLoss();
   if(loss >= InpMaxDailyLoss)
   {
      PrintFormat("[PPA EA] Perte journalière max atteinte: %.2f >= %.2f. Trading suspendu.", loss, InpMaxDailyLoss);
      SendEANotification(StringFormat("[PPA EA] Perte journalière max atteinte: %.2f / %.2f", loss, InpMaxDailyLoss));
      return true;
   }
   return false;
}

//+------------------------------------------------------------------+
//| Check closed positions to export and notify                      |
//+------------------------------------------------------------------+
void CheckOpenPositionsClosures()
{
   int curTotal = PositionsTotal();
   int trackedCount = ArraySize(g_trackedPos);

   // Find which tracked positions disappeared
   for(int t = trackedCount - 1; t >= 0; t--)
   {
      ulong ticket = g_trackedPos[t].ticket;
      bool stillOpen = false;
      for(int p = 0; p < curTotal; p++)
      {
         if(m_pos.SelectByIndex(p))
         {
            if(m_pos.Ticket() == ticket)
            {
               stillOpen = true;
               break;
            }
         }
      }

      if(!stillOpen)
      {
         // Closed! Retrieve exit info from history deals
         double exitP = 0.0;
         double profitCurr = 0.0;
         if(HistorySelect(g_trackedPos[t].openTime, TimeCurrent()))
         {
            int dCount = HistoryDealsTotal();
            for(int d = dCount - 1; d >= 0; d--)
            {
               ulong dTicket = HistoryDealGetTicket(d);
               if(dTicket > 0 && HistoryDealGetInteger(dTicket, DEAL_POSITION_ID) == ticket)
               {
                  if(HistoryDealGetInteger(dTicket, DEAL_ENTRY) == DEAL_ENTRY_OUT)
                  {
                     exitP = HistoryDealGetDouble(dTicket, DEAL_PRICE);
                     profitCurr = HistoryDealGetDouble(dTicket, DEAL_PROFIT);
                     break;
                  }
               }
            }
         }

         double initRisk = MathAbs(g_trackedPos[t].openPrice - g_trackedPos[t].slPrice);
         double rVal = 0.0;
         if(initRisk > 0.0 && exitP > 0.0)
            rVal = (exitP - g_trackedPos[t].openPrice) * (double)g_trackedPos[t].dir / initRisk;

         string sType = (g_trackedPos[t].type == 1 ? "POL1-A" : (g_trackedPos[t].type == 2 ? "POL1-B" : "POL2"));
         string msg = StringFormat("[PPA EA] Position #%lld (%s) Clôturée @ %.5f | P&L: %.2f (%+.1fR)",
                                   ticket, sType, exitP, profitCurr, rVal);
         Print(msg);
         SendEANotification(msg);
         ExportSignalEA("EXIT", TimeCurrent(), g_trackedPos[t].type, g_trackedPos[t].dir, 0.0, g_trackedPos[t].slPrice, exitP, rVal);

         // Remove from tracked array
         for(int j = t; j < trackedCount - 1; j++)
            g_trackedPos[j] = g_trackedPos[j + 1];
         ArrayResize(g_trackedPos, trackedCount - 1);
         trackedCount--;
      }
   }

   // Register newly opened positions
   for(int p = 0; p < curTotal; p++)
   {
      if(m_pos.SelectByIndex(p))
      {
         if(m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber)
         {
            ulong ticket = m_pos.Ticket();
            bool exists = false;
            for(int t = 0; t < trackedCount; t++)
            {
               if(g_trackedPos[t].ticket == ticket) { exists = true; break; }
            }
            if(!exists)
            {
               int sType = 1;
               string cmt = m_pos.Comment();
               if(StringFind(cmt, "POL1B") >= 0) sType = 2;
               else if(StringFind(cmt, "POL2") >= 0) sType = 3;

               TrackedPosition tp;
               tp.ticket    = ticket;
               tp.type      = sType;
               tp.dir       = (m_pos.PositionType() == POSITION_TYPE_BUY) ? 1 : -1;
               tp.openPrice = m_pos.PriceOpen();
               tp.slPrice   = m_pos.StopLoss();
               tp.volume    = m_pos.Volume();
               tp.openTime  = (datetime)m_pos.Time();

               int n = ArraySize(g_trackedPos);
               ArrayResize(g_trackedPos, n + 1);
               g_trackedPos[n] = tp;
               trackedCount++;

               // Mark as traded
               if(sType == 1) g_tradedP1A_PolarityID = g_currentPolarityID;
               if(sType == 2) g_tradedP1B_PolarityID = g_currentPolarityID;
               if(sType == 3) g_tradedP2_PolarityID  = g_currentPolarityID;

               string msg = StringFormat("[PPA EA] Ordre Déclenché -> Position #%lld (%s) %s @ %.5f, SL: %.5f",
                                         ticket, (sType == 1 ? "POL1-A" : (sType == 2 ? "POL1-B" : "POL2")),
                                         (tp.dir == 1 ? "BUY" : "SELL"), tp.openPrice, tp.slPrice);
               Print(msg);
               SendEANotification(msg);
               ExportSignalEA("ENTRY", tp.openTime, sType, tp.dir, tp.openPrice, tp.slPrice, 0.0, 0.0);
            }
         }
      }
   }
}

//+------------------------------------------------------------------+
//| OnTick handling: new bar execution & telemetry                   |
//+------------------------------------------------------------------+
void OnTick()
{
   CheckOpenPositionsClosures();

   datetime barTimes[];
   ArraySetAsSeries(barTimes, true);
   if(CopyTime(_Symbol, _Period, 0, 2, barTimes) < 2) return;

   datetime currentBarTime = barTimes[0];
   datetime closedBarTime  = barTimes[1];

   if(g_lastProcessedBarTime == 0)
   {
      RebuildHistory();
      g_lastProcessedBarTime = closedBarTime;
   }
   else if(closedBarTime > g_lastProcessedBarTime)
   {
      // New bar completed! Process the newly closed bar
      int total = iBars(_Symbol, _Period);
      MqlRates rates[];
      ArraySetAsSeries(rates, true);
      if(CopyRates(_Symbol, _Period, 1, 2, rates) >= 2)
      {
         double mF[2], mS[2], a1[2], a2[2], a3[2], a4[2], mFilt[2], mMid[2], a4x[1];
         ArraySetAsSeries(mF, true); ArraySetAsSeries(mS, true);
         ArraySetAsSeries(a1, true); ArraySetAsSeries(a2, true);
         ArraySetAsSeries(a3, true); ArraySetAsSeries(a4, true);
         ArraySetAsSeries(mFilt, true); ArraySetAsSeries(mMid, true);

         CopyBuffer(h_fast, 0, 1, 2, mF);
         CopyBuffer(h_sig,  0, 1, 2, mS);
         CopyBuffer(h_ma1,  0, 1, 2, a1);
         CopyBuffer(h_ma2,  0, 1, 2, a2);
         CopyBuffer(h_ma3,  0, 1, 2, a3);
         CopyBuffer(h_ma4,  0, 1, 2, a4);

         bool hasHistory = (total >= InpFilterMA + 10);
         bool filtCopied = (hasHistory && CopyBuffer(h_filt, 0, 1, 2, mFilt) == 2);
         bool midCopied  = (hasHistory && CopyBuffer(h_mid,  0, 1, 2, mMid)  == 2);
         bool slCopied   = (midCopied && CopyBuffer(h_ma4, 0, 1 + InpHybridSlope, 1, a4x) == 1);

         bool filterActive = (InpFilterMode == FILTER_ON || (InpFilterMode == FILTER_AUTO && _Period == PERIOD_M1));

         ProcessBar(rates[0].time, rates[0].open, rates[0].high, rates[0].low, rates[0].close, total - 2,
                    mF[0], mS[0], a1[0], a2[0], a3[0], a4[0],
                    (midCopied ? mMid[0] : 0.0), (filtCopied ? mFilt[0] : 0.0), (slCopied ? a4x[0] : 0.0),
                    a1[1], a2[1], a3[1], a4[1],
                    filterActive, hasHistory, midCopied, slCopied, true);
      }
      g_lastProcessedBarTime = closedBarTime;
   }

   UpdateHUD();
}

//+------------------------------------------------------------------+
//| HUD Panel (Comment)                                              |
//+------------------------------------------------------------------+
void UpdateHUD()
{
   if(!InpShowPanel)
   {
      Comment("");
      return;
   }

   string macroStr = "MACRO: ";
   if(InpFilterMode == FILTER_OFF || (InpFilterMode == FILTER_AUTO && _Period != PERIOD_M1))
      macroStr += "Filtre désactivé";
   else if(!g_state.macroUnlocked)
      macroStr += StringFormat("VERROUILLÉ (%s)", (g_state.macroTrend == 1 ? "Acheteur" : "Vendeur"));
   else
      macroStr += StringFormat("DÉVERROUILLÉ (%s)", (g_state.macroTrend == 1 ? "Acheteur" : "Vendeur"));

   string polStr = StringFormat("POL: %s (ID: %s)",
                                (g_state.polState == 1 ? "Haussière" : (g_state.polState == -1 ? "Vendeuse" : "Neutre")),
                                TimeToString(g_currentPolarityID, TIME_DATE|TIME_MINUTES));

   int pendingCount = 0;
   for(int o = OrdersTotal() - 1; o >= 0; o--)
   {
      if(m_ord.SelectByIndex(o) && m_ord.Symbol() == _Symbol && m_ord.Magic() == InpMagicNumber)
         pendingCount++;
   }

   int openCount = 0;
   double openProfit = 0.0;
   for(int p = PositionsTotal() - 1; p >= 0; p--)
   {
      if(m_pos.SelectByIndex(p) && m_pos.Symbol() == _Symbol && m_pos.Magic() == InpMagicNumber)
      {
         openCount++;
         openProfit += m_pos.Profit();
      }
   }

   double dailyLoss = GetDailyLoss();
   double dailyPL   = -dailyLoss;

   string panel = StringFormat(
      "=== Paolo Polarity Alignment EA (Moteur %s) ===\n"
      "%s\n"
      "%s\n"
      "Ordres en attente : %d | Positions ouvertes : %d (P&L latente : %.2f)\n"
      "P&L du jour : %.2f %s\n",
      PPA_ENGINE_VERSION,
      macroStr,
      polStr,
      pendingCount, openCount, openProfit,
      dailyPL, (InpMaxDailyLoss > 0.0 ? StringFormat("| Max perte: %.2f", InpMaxDailyLoss) : "")
   );

   Comment(panel);
}

//+------------------------------------------------------------------+
//| Notifications & Alerts                                           |
//+------------------------------------------------------------------+
void SendEANotification(const string text)
{
   if(InpAlerts) Alert(text);
   if(InpPush)   SendNotification(text);
}

//+------------------------------------------------------------------+
//| CSV Export for Debug & Comparison                                |
//+------------------------------------------------------------------+
void ExportSignalEA(const string action, datetime t, int type, int dir, double entryP, double slP, double exitP, double rVal)
{
   if(!InpDebugExport) return;
   if(g_debugFileHandle == INVALID_HANDLE)
   {
      g_debugFileHandle = FileOpen("PPA_EA_signals.csv", FILE_WRITE|FILE_CSV|FILE_ANSI, ',');
      if(g_debugFileHandle != INVALID_HANDLE)
         FileWrite(g_debugFileHandle, "Time", "Action", "Type", "Direction", "EntryPrice", "SLPrice", "ExitPrice", "R");
   }
   if(g_debugFileHandle != INVALID_HANDLE)
   {
      string sType = (type == 1 ? "POL1-A" : (type == 2 ? "POL1-B" : (type == 3 ? "POL2" : "ALI")));
      string sDir  = (dir == 1 ? "BUY" : "SELL");
      FileWrite(g_debugFileHandle, TimeToString(t, TIME_DATE|TIME_MINUTES), action, sType, sDir,
                DoubleToString(entryP, _Digits), DoubleToString(slP, _Digits),
                DoubleToString(exitP, _Digits), DoubleToString(rVal, 2));
      FileFlush(g_debugFileHandle);
   }
}
//+------------------------------------------------------------------+
