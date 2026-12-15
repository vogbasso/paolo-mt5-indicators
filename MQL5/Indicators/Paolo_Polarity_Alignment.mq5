//+------------------------------------------------------------------+
//|                                    Paolo_Polarity_Alignment.mq5 |
//|                   Copyright 2026, Vogel Sessien Paolo BASSO     |
//|                     https://www.mql5.com/en/users/vogelpaolo     |
//+------------------------------------------------------------------+
#property copyright "Vogel Sessien Paolo BASSO"
#property link      "https://www.mql5.com/en/users/vogelpaolo"
#property version   "1.00"
#property indicator_separate_window

#property indicator_minimum 0.0
#property indicator_maximum 2.4

#property indicator_buffers 13
#property indicator_plots   6

//--- Plot 1: Polarity Ribbon (Top Band 1.1 -> 1.5)
#property indicator_label1  "Polarity Ribbon"
#property indicator_type1   DRAW_COLOR_HISTOGRAM2
#property indicator_color1  clrCrimson, clrLimeGreen, clrDimGray
#property indicator_style1  STYLE_SOLID
#property indicator_width1  4

//--- Plot 2: Alignment Ribbon (Middle Band 0.5 -> 0.9)
#property indicator_label2  "Alignment Ribbon"
#property indicator_type2   DRAW_COLOR_HISTOGRAM2
#property indicator_color2  clrLimeGreen, clrCrimson, clrOrange
#property indicator_style2  STYLE_SOLID
#property indicator_width2  4

//--- Plot 3: Macro Trend Lock Ribbon (Bottom Band 0.0 -> 0.4)
#property indicator_label3  "Macro Lock Ribbon"
#property indicator_type3   DRAW_COLOR_HISTOGRAM2
#property indicator_color3  clrLimeGreen, clrCrimson, clrDimGray
#property indicator_style3  STYLE_SOLID
#property indicator_width3  4

//--- Plot 4: Macro Unlock Marker
#property indicator_label4  "Macro Unlock Marker"
#property indicator_type4   DRAW_ARROW
#property indicator_style4  STYLE_SOLID
#property indicator_width4  2

//--- Plot 5: Alignment Start: 1280 cross
#property indicator_label5  "Alignment: 1280 cross"
#property indicator_type5   DRAW_ARROW
#property indicator_style5  STYLE_SOLID
#property indicator_width5  2

//--- Plot 6: Alignment Start: continuation
#property indicator_label6  "Alignment: continuation"
#property indicator_type6   DRAW_ARROW
#property indicator_style6  STYLE_SOLID
#property indicator_width6  2

//+------------------------------------------------------------------+
//| Enums                                                            |
//+------------------------------------------------------------------+
enum ENUM_APP_LANG
{
   LANG_AUTO = 0, // Auto (Terminal Language)
   LANG_EN   = 1, // English
   LANG_FR   = 2  // Français
};

enum ENUM_FILTER_MODE
{
   FILTER_AUTO = 0, // Auto (M1 uniquement / M1 only)
   FILTER_ON   = 1, // Toujours actif / Always on
   FILTER_OFF  = 2  // Désactivé / Disabled
};

enum ENUM_TRADE_DIR
{
   DIR_BOTH      = 0, // Les 2 sens / Both
   DIR_BUY_ONLY  = 1, // Achat uniquement / Buy only
   DIR_SELL_ONLY = 2  // Vente uniquement / Sell only
};

//+------------------------------------------------------------------+
//| Input Parameters                                                 |
//+------------------------------------------------------------------+
input group "=== 0. Langue / Language ==="
input ENUM_APP_LANG      InpLanguage            = LANG_AUTO;    // Langue / Language (Auto/EN/FR)

input group "=== 1. Moyennes Mobiles / Moving Averages ==="
input int                InpFast                = 5;            // MM Rapide Entrée / Fast Entry MA (5)
input int                InpSignal              = 20;           // MM Signal & Polarité / Signal & Polarity MA (20)
input int                InpMA1                 = 80;           // Période MM 1 / MA 1 Period (80)
input int                InpMA2                 = 320;          // Période MM 2 / MA 2 Period (320)
input int                InpMA3                 = 1280;         // Période MM 3 / MA 3 Period (1280)
input int                InpMA4                 = 5120;         // Période MM 4 / MA 4 Period (5120)
input int                InpFilterMA            = 81920;        // Période Filtre Polarité / Filter MA (81920)
input ENUM_MA_METHOD     InpMAMethod            = MODE_SMA;     // Méthode des MM / MA Method
input ENUM_APPLIED_PRICE InpPrice               = PRICE_CLOSE;  // Prix appliqué / Applied Price

input group "=== 2. Système 1 : Polarité / System 1: Polarity ==="
input bool               InpShowPOL             = true;         // [✔] Afficher Système Polarité / Show Polarity
input ENUM_TRADE_DIR     InpDirectionPOL        = DIR_BOTH;     // Direction autorisée POL / Allowed POL Direction
input ENUM_FILTER_MODE   InpFilterMode          = FILTER_AUTO;  // Filtre MM81920 / Macro Trend Lock Mode
input int                InpCloudMA             = 20480;        // MM du cloud hybride / Hybrid cloud MA (20480)
input int                InpHybridSlope         = 1280;         // Pente MM5120 sur N bougies / MA5120 slope bars (1280)
input bool               InpShowUnlockMark      = true;         // [✔] Marqueur déverrouillage macro / Show Unlock Mark
input color              InpColorUnlock         = clrGold;      // Couleur déverrouillage macro / Unlock Color
input bool               InpEnablePOL1A         = true;         // [✔] Activer POL1-A / Enable POL1-A
input bool               InpEnablePOL1B         = true;         // [✔] Activer POL1-B / Enable POL1-B
input bool               InpEnablePOL2          = true;         // [✔] Activer POL2 / Enable POL2
input double             InpMinSLPercent        = 0.15;         // Distance SL min (% du prix) / Min SL Dist (%)
input color              InpColorPol1ABuy       = clrDodgerBlue;// Couleur POL1-A Achat / POL1-A Buy Color
input color              InpColorPol1ASell      = clrOrangeRed; // Couleur POL1-A Vente / POL1-A Sell Color
input color              InpColorPol1BBuy       = clrDeepSkyBlue;// Couleur POL1-B Achat / POL1-B Buy Color
input color              InpColorPol1BSell      = clrTomato;    // Couleur POL1-B Vente / POL1-B Sell Color
input color              InpColorPol2Buy        = clrLimeGreen; // Couleur POL2 Achat / POL2 Buy Color
input color              InpColorPol2Sell       = clrMagenta;   // Couleur POL2 Vente / POL2 Sell Color

input group "=== 3. Système 2 : Alignement / System 2: Alignment ==="
input bool               InpShowAliRibbon       = true;         // [✔] Afficher le ruban Alignement / Show Alignment ribbon
input bool               InpShowAliSignals      = false;        // [ ] Afficher les signaux ALI / Show ALI signals
input ENUM_TRADE_DIR     InpDirectionALI        = DIR_BOTH;     // Direction autorisée ALI / Allowed ALI Direction
input color              InpColorAliBuy         = clrLime;      // Couleur ALI Achat / ALI Buy Color
input color              InpColorAliSell        = clrCrimson;   // Couleur ALI Vente / ALI Sell Color
input bool               InpShowAlignMarks      = false;        // [ ] Afficher marqueurs alignement dans sous-fenêtre
input color              InpColorCross          = clrDodgerBlue;// Couleur croisement 1280 / 1280 cross color
input color              InpColorCont           = clrMagenta;   // Couleur continuation / Continuation color

input group "=== 4. Télémétrie Graphique / Chart Telemetry ==="
input int                InpPriceMarkSize       = 5;            // Taille marqueurs bougies / Candle marker size
input double             InpPriceMarkOffsetATR  = 0.5;          // Écart bougie en ATR(14) / Candle offset in ATR
input bool               InpPriceLabel          = true;         // Étiquettes de prix / Price text labels
input int                InpPriceLabelSize      = 9;            // Taille police étiquettes / Label font size
input bool               InpPriceVLine          = true;         // Lignes verticales de signal / Vertical lines
input bool               InpShowStatusLines     = true;         // [✔] Afficher les 2 lignes d'état en sous-fenêtre
input int                InpStatusFontSize      = 9;            // Taille police de l'état / Status font size

input group "=== 5. Alertes / Alerts ==="
input bool               InpAlerts              = false;        // [✔] Alertes sonores & pop-up / Sound & pop-up alerts
input bool               InpEnablePush          = false;        // Notifications push mobiles / Mobile push notifications

//+------------------------------------------------------------------+
//| Indicator Buffers                                                |
//+------------------------------------------------------------------+
double BufferPolLow[];
double BufferPolHigh[];
double BufferPolColor[];
double BufferAliLow[];
double BufferAliHigh[];
double BufferAliColor[];
double BufferLockLow[];
double BufferLockHigh[];
double BufferLockColor[];
double BufferUnlock[];
double BufferCross1280[];
double BufferContinuation[];
double BufferAliHold[];

int      h_fast, h_sig, h_ma1, h_ma2, h_ma3, h_ma4, h_filt, h_atr;
int      h_mid = INVALID_HANDLE;   // MM20480 du cloud hybride
bool     isFrench = false;
bool     firstRun = true;
datetime lastAlertTime = 0;
string   objPrefix = "";
static bool g_warnedHistory = false;

// State Structures
struct VirtualTrade
{
   bool     active;
   datetime entryTime;
   double   entryPrice;
   double   slPrice;
   double   initialRisk;
   int      tradeDir;   // +1 Buy, -1 Sell
   int      subType;    // 1=POL1-A, 2=POL1-B, 3=POL2, 4=ALI
   int      exitReason; // 0=None, 1=SL, 2=PolChange, 3=RibbonDeep, 4=RibbonCross
   double   exitR;
};

struct PolSetup
{
   double   extPrice;
   double   freezeLevel;
   datetime freezeTime;
   int      nbEntrees;
};

struct FullState
{
   // Macro Lock State
   int           macroTrend;      // +1 Bullish (MA5120 > MA81920), -1 Bearish, 0 Unknown
   bool          macroUnlocked;   // true when MA1280 crosses MA5120 in macro trend direction
   int           unlockTrigger;   // +1 Bull unlocked on this bar, -1 Bear unlocked, 0 none

   // 1. Polarity State
   int           polState;        // +1 Bullish, -1 Bearish, 0 Initial
   double        curExt;          // Highest high (Bull) or Lowest low (Bear)
   double        prevExt;         // Inherited SL from prior regime extreme
   
   // D2 Flags
   bool          d2_vu;
   bool          d2_profond;      // MA80 alone under MA1280 (for buy)
   bool          d2_realigne;     // Strict alignment regained
   
   PolSetup      setupE1;
   PolSetup      setupD2;
   
   VirtualTrade  tradeE1;
   VirtualTrade  tradeD2;

   // 2. Alignment State
   int           aliRibbonState;  // +1 Green, -1 Red, 0 Orange
   int           aliArmState;     // 0 None, +1 Armed Buy, -1 Armed Sell
   double        aliExtPrice;
   double        aliFreezeLevel;
   datetime      aliFreezeTime;
   VirtualTrade  tradeALI;
};

FullState g_stateHistory[];

//+------------------------------------------------------------------+
void InitLanguage()
{
   if(InpLanguage == LANG_FR) isFrench = true;
   else if(InpLanguage == LANG_EN) isFrench = false;
   else
   {
      string lang = TerminalInfoString(TERMINAL_LANGUAGE);
      isFrench = (StringFind(lang, "French") >= 0 || StringFind(lang, "Français") >= 0 || StringFind(lang, "french") >= 0);
   }
}

//+------------------------------------------------------------------+
//| Graphic Helpers (Window 0 & Subwindow)                           |
//+------------------------------------------------------------------+
bool DrawSignal(string tag, datetime t, double price, int arrowCode, color c, string text, bool below, double curATR)
{
   if(curATR <= 0.0) curATR = _Point * 10;
   string arrowName = objPrefix + tag;
   string textName  = objPrefix + tag + "_T";

   ObjectDelete(0, arrowName);
   ObjectDelete(0, textName);

   if(ObjectCreate(0, arrowName, OBJ_ARROW, 0, t, price))
   {
      ObjectSetInteger(0, arrowName, OBJPROP_ARROWCODE, arrowCode);
      ObjectSetInteger(0, arrowName, OBJPROP_COLOR, c);
      ObjectSetInteger(0, arrowName, OBJPROP_WIDTH, 3);
      ObjectSetInteger(0, arrowName, OBJPROP_ANCHOR, below ? ANCHOR_TOP : ANCHOR_BOTTOM);
      ObjectSetInteger(0, arrowName, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, arrowName, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, arrowName, OBJPROP_BACK, false);
      ObjectSetString(0,  arrowName, OBJPROP_TOOLTIP, text);
   }

   if(InpPriceLabel)
   {
      double textPrice = below ? (price - 0.6 * curATR) : (price + 0.6 * curATR);
      ENUM_ANCHOR_POINT txtAnchor = below ? ANCHOR_UPPER : ANCHOR_LOWER;

      if(ObjectCreate(0, textName, OBJ_TEXT, 0, t, textPrice))
      {
         ObjectSetString(0,  textName, OBJPROP_TEXT, text);
         ObjectSetString(0,  textName, OBJPROP_FONT, "Arial Black");
         ObjectSetInteger(0, textName, OBJPROP_FONTSIZE, InpPriceLabelSize);
         ObjectSetInteger(0, textName, OBJPROP_COLOR, c);
         ObjectSetInteger(0, textName, OBJPROP_ANCHOR, txtAnchor);
         ObjectSetInteger(0, textName, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, textName, OBJPROP_HIDDEN, true);
         ObjectSetInteger(0, textName, OBJPROP_BACK, false);
         ObjectSetString(0,  textName, OBJPROP_TOOLTIP, text);
      }
   }
   return true;
}

bool DrawPriceVLine(string tag, datetime t, color c)
{
   string name = objPrefix + tag;
   ObjectDelete(0, name);
   if(ObjectCreate(0, name, OBJ_VLINE, 0, t, 0))
   {
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DOT);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      return true;
   }
   return false;
}

void DrawHLineSegment(string tag, datetime t1, datetime t2, double price, color c, ENUM_LINE_STYLE style, int width, string tooltip)
{
   string name = objPrefix + tag;
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price);
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_STYLE, style);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
      ObjectSetString(0,  name, OBJPROP_TOOLTIP, tooltip);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
   else
   {
      ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
      ObjectSetDouble(0,  name, OBJPROP_PRICE, 0, price);
      ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
      ObjectSetDouble(0,  name, OBJPROP_PRICE, 1, price);
      ObjectSetInteger(0, name, OBJPROP_COLOR, c); // Consistance couleur SL
   }
}

void DeleteHLineSegment(string tag)
{
   ObjectDelete(0, objPrefix + tag);
}

void DrawCustomText(string tag, datetime t, double price, string text, color c, ENUM_ANCHOR_POINT anchor)
{
   string name = objPrefix + tag;
   ObjectDelete(0, name);
   if(ObjectCreate(0, name, OBJ_TEXT, 0, t, price))
   {
      ObjectSetString(0,  name, OBJPROP_TEXT, text);
      ObjectSetString(0,  name, OBJPROP_FONT, "Arial Black");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
   }
}

void RenderStackedStatus(string line1, string line2, color c1, color c2)
{
   string name1 = objPrefix + "STATUS_L1";
   string name2 = objPrefix + "STATUS_L2";

   if(!InpShowStatusLines)
   {
      ObjectDelete(0, name1);
      ObjectDelete(0, name2);
      return;
   }

   int subwin = ChartWindowFind();
   if(subwin < 0) subwin = 1;

   int w1 = ObjectFind(0, name1);
   if(w1 >= 0 && w1 != subwin) ObjectDelete(0, name1);
   int w2 = ObjectFind(0, name2);
   if(w2 >= 0 && w2 != subwin) ObjectDelete(0, name2);

   // Truncate safely <= 63 chars
   string t1 = line1;
   if(StringLen(t1) > 63) t1 = StringSubstr(t1, 0, 63);
   string t2 = line2;
   if(StringLen(t2) > 63) t2 = StringSubstr(t2, 0, 63);

   if(ObjectFind(0, name1) < 0)
   {
      ObjectCreate(0, name1, OBJ_LABEL, subwin, 0, 0);
      ObjectSetInteger(0, name1, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, name1, OBJPROP_ANCHOR, ANCHOR_RIGHT_UPPER);
      ObjectSetInteger(0, name1, OBJPROP_XDISTANCE, 10);
      ObjectSetInteger(0, name1, OBJPROP_YDISTANCE, 4);
      ObjectSetString(0,  name1, OBJPROP_FONT, "Segoe UI");
      ObjectSetInteger(0, name1, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name1, OBJPROP_HIDDEN, true);
   }
   ObjectSetString(0,  name1, OBJPROP_TEXT, t1);
   ObjectSetInteger(0, name1, OBJPROP_FONTSIZE, InpStatusFontSize);
   ObjectSetInteger(0, name1, OBJPROP_COLOR, c1);

   if(ObjectFind(0, name2) < 0)
   {
      ObjectCreate(0, name2, OBJ_LABEL, subwin, 0, 0);
      ObjectSetInteger(0, name2, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, name2, OBJPROP_ANCHOR, ANCHOR_RIGHT_UPPER);
      ObjectSetInteger(0, name2, OBJPROP_XDISTANCE, 10);
      ObjectSetInteger(0, name2, OBJPROP_YDISTANCE, 20);
      ObjectSetString(0,  name2, OBJPROP_FONT, "Segoe UI");
      ObjectSetInteger(0, name2, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name2, OBJPROP_HIDDEN, true);
   }
   ObjectSetString(0,  name2, OBJPROP_TEXT, t2);
   ObjectSetInteger(0, name2, OBJPROP_FONTSIZE, InpStatusFontSize);
   ObjectSetInteger(0, name2, OBJPROP_COLOR, c2);
}

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   InitLanguage();

   if(InpMA1 <= 0 || InpMA2 <= 0 || InpMA3 <= 0 || InpMA4 <= 0 || InpFast <= 0 || InpSignal <= 0)
   {
      Print(isFrench ? "Erreur : Toutes les périodes des moyennes doivent être > 0."
                     : "Error: All moving average periods must be > 0.");
      return INIT_PARAMETERS_INCORRECT;
   }

   objPrefix = StringFormat("PPA_%d_%d_%d_%d_", InpMA1, InpMA2, InpMA3, InpMA4);

   SetIndexBuffer(0,  BufferPolLow,       INDICATOR_DATA);
   SetIndexBuffer(1,  BufferPolHigh,      INDICATOR_DATA);
   SetIndexBuffer(2,  BufferPolColor,     INDICATOR_COLOR_INDEX);
   SetIndexBuffer(3,  BufferAliLow,       INDICATOR_DATA);
   SetIndexBuffer(4,  BufferAliHigh,      INDICATOR_DATA);
   SetIndexBuffer(5,  BufferAliColor,     INDICATOR_COLOR_INDEX);
   SetIndexBuffer(6,  BufferLockLow,      INDICATOR_DATA);
   SetIndexBuffer(7,  BufferLockHigh,     INDICATOR_DATA);
   SetIndexBuffer(8,  BufferLockColor,    INDICATOR_COLOR_INDEX);
   SetIndexBuffer(9,  BufferUnlock,       INDICATOR_DATA);
   SetIndexBuffer(10, BufferCross1280,    INDICATOR_DATA);
   SetIndexBuffer(11, BufferContinuation, INDICATOR_DATA);
   SetIndexBuffer(12, BufferAliHold,      INDICATOR_CALCULATIONS);

   // Plot 1: Polarity Ribbon (1.1 -> 1.5)
   PlotIndexSetInteger(0, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, clrCrimson);   // Bearish
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, clrLimeGreen); // Bullish
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 2, clrDimGray);   // Undefined
   PlotIndexSetDouble(0,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Plot 2: Alignment Ribbon (0.5 -> 0.9)
   PlotIndexSetInteger(1, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 0, clrLimeGreen); // Bullish
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 1, clrCrimson);   // Bearish
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 2, clrOrange);    // Neutral
   PlotIndexSetDouble(1,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Plot 3: Macro Trend Lock Ribbon (0.0 -> 0.4)
   PlotIndexSetInteger(2, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, 0, clrLimeGreen); // Unlocked Bullish
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, 1, clrCrimson);   // Unlocked Bearish
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, 2, clrDimGray);   // Locked / Disabled
   PlotIndexSetDouble(2,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Plot 4: Macro Unlock Marker
   PlotIndexSetInteger(3, PLOT_DRAW_TYPE, InpShowUnlockMark ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(3, PLOT_ARROW, 233);
   PlotIndexSetInteger(3, PLOT_LINE_COLOR, InpColorUnlock);
   PlotIndexSetInteger(3, PLOT_LINE_WIDTH, 2);
   PlotIndexSetDouble(3,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Plot 5: Alignment Start: 1280 cross
   PlotIndexSetInteger(4, PLOT_DRAW_TYPE, InpShowAlignMarks ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(4, PLOT_ARROW, 117);
   PlotIndexSetInteger(4, PLOT_LINE_COLOR, InpColorCross);
   PlotIndexSetInteger(4, PLOT_LINE_WIDTH, 2);
   PlotIndexSetDouble(4,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Plot 6: Alignment Start: continuation
   PlotIndexSetInteger(5, PLOT_DRAW_TYPE, InpShowAlignMarks ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(5, PLOT_ARROW, 159);
   PlotIndexSetInteger(5, PLOT_LINE_COLOR, InpColorCont);
   PlotIndexSetInteger(5, PLOT_LINE_WIDTH, 2);
   PlotIndexSetDouble(5,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   int maxMA = MathMax(MathMax(InpMA1, InpMA2), MathMax(InpMA3, InpMA4));
   for(int p = 0; p < 6; p++)
      PlotIndexSetInteger(p, PLOT_DRAW_BEGIN, maxMA);

   IndicatorSetInteger(INDICATOR_LEVELS, 0);

   string shortName = StringFormat("Paolo Polarity + Alignment (%d/%d/%d/%d)", InpMA1, InpMA2, InpMA3, InpMA4);
   IndicatorSetString(INDICATOR_SHORTNAME, shortName);

   PlotIndexSetString(0, PLOT_LABEL, isFrench ? "Ruban Polarité (1.1-1.5)" : "Polarity Ribbon (1.1-1.5)");
   PlotIndexSetString(1, PLOT_LABEL, isFrench ? "Ruban Alignement (0.5-0.9)" : "Alignment Ribbon (0.5-0.9)");
   PlotIndexSetString(2, PLOT_LABEL, isFrench ? "Ruban Verrou Macro (0.0-0.4)" : "Macro Lock Ribbon (0.0-0.4)");
   PlotIndexSetString(3, PLOT_LABEL, isFrench ? "Déverrouillage Macro (1280/5120)" : "Macro Unlock (1280/5120)");
   PlotIndexSetString(4, PLOT_LABEL, isFrench ? "Alignement : croisement 1280" : "Alignment: 1280 cross");
   PlotIndexSetString(5, PLOT_LABEL, isFrench ? "Alignement : continuation" : "Alignment: continuation");

   h_fast   = iMA(_Symbol, _Period, InpFast,     0, InpMAMethod, InpPrice);
   h_sig    = iMA(_Symbol, _Period, InpSignal,   0, InpMAMethod, InpPrice);
   h_ma1    = iMA(_Symbol, _Period, InpMA1,      0, InpMAMethod, InpPrice);
   h_ma2    = iMA(_Symbol, _Period, InpMA2,      0, InpMAMethod, InpPrice);
   h_ma3    = iMA(_Symbol, _Period, InpMA3,      0, InpMAMethod, InpPrice);
   h_ma4    = iMA(_Symbol, _Period, InpMA4,      0, InpMAMethod, InpPrice);
   h_filt   = iMA(_Symbol, _Period, InpFilterMA, 0, InpMAMethod, InpPrice);
   h_mid    = iMA(_Symbol, _Period, InpCloudMA,  0, InpMAMethod, InpPrice);
   h_atr    = iATR(_Symbol, _Period, 14);

   if(h_fast == INVALID_HANDLE || h_sig == INVALID_HANDLE || h_ma1 == INVALID_HANDLE || 
      h_ma2 == INVALID_HANDLE || h_ma3 == INVALID_HANDLE || h_ma4 == INVALID_HANDLE || 
      h_filt == INVALID_HANDLE || h_mid == INVALID_HANDLE || h_atr == INVALID_HANDLE)
   {
      Print(isFrench ? "Erreur initialisation handles MA." : "Failed to initialize MA handles.");
      return INIT_FAILED;
   }

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   IndicatorRelease(h_fast);
   IndicatorRelease(h_sig);
   IndicatorRelease(h_ma1);
   IndicatorRelease(h_ma2);
   IndicatorRelease(h_ma3);
   IndicatorRelease(h_ma4);
   IndicatorRelease(h_filt);
   if(h_mid != INVALID_HANDLE) IndicatorRelease(h_mid);
   IndicatorRelease(h_atr);
   ObjectsDeleteAll(0, objPrefix);
}


//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   int maxMA = MathMax(MathMax(InpMA1, InpMA2), MathMax(InpMA3, InpMA4));
   if(rates_total < maxMA + 25) return 0;

   bool objChanged = false;

   if(prev_calculated == 0)
   {
      ObjectsDeleteAll(0, objPrefix);
      objChanged = true;
   }

   if(BarsCalculated(h_fast) < rates_total || BarsCalculated(h_sig) < rates_total ||
      BarsCalculated(h_ma1) < rates_total || BarsCalculated(h_ma2) < rates_total ||
      BarsCalculated(h_ma3) < rates_total || BarsCalculated(h_ma4) < rates_total ||
      BarsCalculated(h_atr) < rates_total)
      return 0;

   bool filterActive = (InpFilterMode == FILTER_ON || (InpFilterMode == FILTER_AUTO && _Period == PERIOD_M1));

   // Avertissement historique insuffisant pour la MM81920
   bool hasEnoughHistory = (rates_total >= InpFilterMA + 10);
   if(filterActive && !hasEnoughHistory)
   {
      if(!g_warnedHistory)
      {
         Print(isFrench ? "MACRO: historique insuffisant (81920 bougies requises)"
                        : "MACRO: not enough history (81920 bars required)");
         g_warnedHistory = true;
      }
   }

   if(filterActive && hasEnoughHistory)
   {
      if(BarsCalculated(h_filt) < rates_total) return 0;
      if(BarsCalculated(h_mid) < rates_total)  return 0;
   }

   if(firstRun)
   {
      if(rates_total > 2) lastAlertTime = time[rates_total - 2];
      firstRun = false;
   }

   int start = (prev_calculated == 0) ? 0 : prev_calculated - 1;
   int to_copy = (prev_calculated == 0) ? rates_total : (rates_total - start + 2);
   if(to_copy > rates_total) to_copy = rates_total;

   double mF[], mS[], a1[], a2[], a3[], a4[], mFilt[], atr[];
   ArraySetAsSeries(mF, false);
   ArraySetAsSeries(mS, false);
   ArraySetAsSeries(a1, false);
   ArraySetAsSeries(a2, false);
   ArraySetAsSeries(a3, false);
   ArraySetAsSeries(a4, false);
   ArraySetAsSeries(mFilt, false);
   ArraySetAsSeries(atr, false);

   if(CopyBuffer(h_fast,   0, 0, to_copy, mF) != to_copy) return 0;
   if(CopyBuffer(h_sig,    0, 0, to_copy, mS) != to_copy) return 0;
   if(CopyBuffer(h_ma1,    0, 0, to_copy, a1) != to_copy) return 0;
   if(CopyBuffer(h_ma2,    0, 0, to_copy, a2) != to_copy) return 0;
   if(CopyBuffer(h_ma3,    0, 0, to_copy, a3) != to_copy) return 0;
   if(CopyBuffer(h_ma4,    0, 0, to_copy, a4) != to_copy) return 0;
   if(CopyBuffer(h_atr,    0, 0, to_copy, atr) != to_copy) return 0;

   bool filtCopied = false;
   if(hasEnoughHistory && CopyBuffer(h_filt, 0, 0, to_copy, mFilt) == to_copy)
      filtCopied = true;

   double mMid[], a4x[];
   ArraySetAsSeries(mMid, false);
   ArraySetAsSeries(a4x, false);
   int base_x = 0;
   bool midCopied = false;
   if(hasEnoughHistory && CopyBuffer(h_mid, 0, 0, to_copy, mMid) == to_copy)
   {
      int ext = MathMin(rates_total, to_copy + InpHybridSlope);
      if(CopyBuffer(h_ma4, 0, 0, ext, a4x) == ext)
      {
         base_x = rates_total - ext;
         midCopied = true;
      }
   }

   int base_idx = rates_total - to_copy;

   if(ArraySize(g_stateHistory) < rates_total)
      ArrayResize(g_stateHistory, rates_total + 500);

   bool lastMacroUnlocked = false;
   int  lastMacroTrend = 0;

   for(int i = start; i < rates_total; i++)
   {
      BufferUnlock[i]       = EMPTY_VALUE;
      BufferCross1280[i]    = EMPTY_VALUE;
      BufferContinuation[i] = EMPTY_VALUE;
      datetime cTime = time[i];

      // Clean intrabar temporary objects on current bar
      if(prev_calculated > 0)
      {
         string tStr = IntegerToString((long)cTime);
         string prefixes[4] = {"P1_", "P2_", "AL_", "MACRO_"};
         for(int p=0; p<4; p++)
         {
            string pr = objPrefix + prefixes[p];
            if(ObjectFind(0, pr + "E_" + tStr) >= 0)        { ObjectDelete(0, pr + "E_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "E_" + tStr + "_T") >= 0)   { ObjectDelete(0, pr + "E_" + tStr + "_T"); objChanged = true; }
            if(ObjectFind(0, pr + "IGN_" + tStr) >= 0)      { ObjectDelete(0, pr + "IGN_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "IGN_" + tStr + "_T") >= 0) { ObjectDelete(0, pr + "IGN_" + tStr + "_T"); objChanged = true; }
            if(ObjectFind(0, pr + "X_" + tStr) >= 0)        { ObjectDelete(0, pr + "X_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "X_" + tStr + "_T") >= 0)   { ObjectDelete(0, pr + "X_" + tStr + "_T"); objChanged = true; }
            if(ObjectFind(0, pr + "V_" + tStr) >= 0)        { ObjectDelete(0, pr + "V_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "TXT_" + tStr) >= 0)      { ObjectDelete(0, pr + "TXT_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "SL_" + tStr) >= 0)       { ObjectDelete(0, pr + "SL_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "SL_TXT_" + tStr) >= 0)   { ObjectDelete(0, pr + "SL_TXT_" + tStr); objChanged = true; }
         }
      }

      if(i < maxMA - 1)
      {
         BufferPolLow[i]    = EMPTY_VALUE;
         BufferPolHigh[i]   = EMPTY_VALUE;
         BufferPolColor[i]  = 2;
         BufferAliLow[i]    = EMPTY_VALUE;
         BufferAliHigh[i]   = EMPTY_VALUE;
         BufferAliColor[i]  = 2;
         BufferLockLow[i]   = EMPTY_VALUE;
         BufferLockHigh[i]  = EMPTY_VALUE;
         BufferLockColor[i] = 2;
         BufferAliHold[i]   = 0.0;
         FullState emp; ZeroMemory(emp);
         g_stateHistory[i] = emp;
         continue;
      }

      int k = i - base_idx;
      double cOpen  = open[i];
      double cHigh  = high[i];
      double cLow   = low[i];
      double cClose = close[i];
      double curATR = atr[k];
      if(curATR <= 0.0) curATR = _Point * 10;

      double maFastVal = mF[k];
      double maSigVal  = mS[k];
      double val1      = a1[k];
      double val2      = a2[k];
      double val3      = a3[k];
      double val4      = a4[k];
      double fV        = (filtCopied && ArraySize(mFilt) > k) ? mFilt[k] : 0.0;

      int k_prev = (i > 0) ? (i - 1 - base_idx) : 0;
      if(k_prev < 0) k_prev = 0;
      double val1_p = a1[k_prev];
      double val2_p = a2[k_prev];
      double val3_p = a3[k_prev];
      double val4_p = a4[k_prev];

      // Retrieve state from prior closed bar
      FullState st = (i > 0) ? g_stateHistory[i - 1] : g_stateHistory[0];
      st.tradeE1.exitReason = 0;
      st.tradeD2.exitReason = 0;
      st.tradeALI.exitReason = 0;
      st.unlockTrigger = 0;

      // ==============================================================
      // 0. VERROU DE TENDANCE LONGUE (MA5120 vs MA81920 + MA1280/5120)
      // ==============================================================
      int curMacro = 0;
      bool hasFiltVal = (filterActive && hasEnoughHistory && fV > 0.0 && fV != EMPTY_VALUE && i >= InpFilterMA - 1);
      if(hasFiltVal)
      {
         if(val4 > fV)      curMacro = 1;
         else if(val4 < fV) curMacro = -1;
      }

      if(filterActive)
      {
         if(!hasEnoughHistory)
         {
            st.macroTrend    = 0;
            st.macroUnlocked = false;
         }
         else
         {
            // Nouveau cycle de tendance longue -> VERROUILLAGE
            if(curMacro != 0 && curMacro != st.macroTrend)
            {
               st.macroTrend    = curMacro;
               st.macroUnlocked = false;
            }

            // Condition de déverrouillage : 1er croisement MA1280 sur MA5120 dans le sens de la tendance longue
            if(st.macroTrend != 0 && !st.macroUnlocked)
            {
               if(st.macroTrend == 1 && val3 > val4 && val3_p <= val4_p)
               {
                  st.macroUnlocked = true;
                  st.unlockTrigger = 1;
                  BufferUnlock[i]  = 0.45;
                  if(InpPriceVLine)
                  {
                     DrawPriceVLine("MACRO_V_" + IntegerToString((long)cTime), cTime, InpColorUnlock);
                     DrawCustomText("MACRO_TXT_" + IntegerToString((long)cTime), cTime, cHigh + curATR, isFrench ? "Déverrouillage achat" : "Unlock buy", InpColorUnlock, ANCHOR_LOWER);
                  }
               }
               else if(st.macroTrend == -1 && val3 < val4 && val3_p >= val4_p)
               {
                  st.macroUnlocked = true;
                  st.unlockTrigger = -1;
                  BufferUnlock[i]  = 0.45;
                  if(InpPriceVLine)
                  {
                     DrawPriceVLine("MACRO_V_" + IntegerToString((long)cTime), cTime, InpColorUnlock);
                     DrawCustomText("MACRO_TXT_" + IntegerToString((long)cTime), cTime, cLow - curATR, isFrench ? "Déverrouillage vente" : "Unlock sell", InpColorUnlock, ANCHOR_UPPER);
                  }
               }
            }
         }
      }
      else
      {
         // Filtre désactivé : autoriser les deux sens, pas de verrou
         st.macroTrend    = (val4 > fV) ? 1 : -1;
         st.macroUnlocked = true;
      }

      // Ruban Verrou Macro (0.0 -> 0.4) : gris = verrouillé ou filtre off ; vert = acheteur déverrouillé ; rouge = vendeur déverrouillé
      BufferLockLow[i]  = 0.0;
      BufferLockHigh[i] = 0.4;
      if(!filterActive)
         BufferLockColor[i] = 2; // Gris foncé (filtre désactivé)
      else if(!st.macroUnlocked)
         BufferLockColor[i] = 2; // Gris (verrouillé)
      else
         BufferLockColor[i] = (st.macroTrend == 1) ? 0 : 1; // Vert si achat, Rouge si vente

      // Règle du cloud 20480/81920
      bool inCloud = false;
      bool passCloud = true;
      if(filterActive && hasFiltVal && midCopied && i >= InpCloudMA - 1)
      {
         double mid = mMid[k];
         int kx = i - base_x;
         if(mid > 0.0 && mid != EMPTY_VALUE && kx - InpHybridSlope >= 0)
         {
            double cLo = MathMin(mid, fV), cHi = MathMax(mid, fV);
            inCloud = (val4 > cLo && val4 < cHi);
            if(inCloud)
            {
               double slope = a4x[kx] - a4x[kx - InpHybridSlope];
               if(st.macroTrend == 1)
                  passCloud = (cClose > val4 && val3 > val4 && slope > 0.0);
               else if(st.macroTrend == -1)
                  passCloud = (cClose < val4 && val3 < val4 && slope < 0.0);
            }
         }
      }

      // ==============================================================
      // 1. SYSTÈME POLARITÉ (3 MOYENNES : MA2, MA3, MA4)
      // ==============================================================
      double polTop = MathMax(val2, MathMax(val3, val4));
      double polBot = MathMin(val2, MathMin(val3, val4));

      int prevPol = st.polState;
      if(maSigVal > polTop)       st.polState = 1;  // Bullish Polarity
      else if(maSigVal < polBot)  st.polState = -1; // Bearish Polarity

      // Polarity Flip Trigger
      if(prevPol == 0 && st.polState != 0)
      {
         st.curExt = (st.polState == 1) ? cHigh : cLow;
         st.prevExt = 0.0; // No trade until first complete flip
         st.d2_vu = false; st.d2_profond = false; st.d2_realigne = false;
         ZeroMemory(st.setupE1); ZeroMemory(st.setupD2);
      }
      else if(st.polState != prevPol && prevPol != 0)
      {
         // Close open polarity trades on flip
         datetime exitT = cTime;
         if(st.tradeE1.active)
         {
            color cPol1 = (st.tradeE1.tradeDir == 1) ? ((st.tradeE1.subType == 1) ? InpColorPol1ABuy : InpColorPol1BBuy)
                                                     : ((st.tradeE1.subType == 1) ? InpColorPol1ASell : InpColorPol1BSell);
            DrawHLineSegment("P1_SL_" + IntegerToString((long)st.tradeE1.entryTime), st.tradeE1.entryTime, exitT, st.tradeE1.slPrice, cPol1, STYLE_SOLID, 2, "SL POL1");
            double rRes = (cClose - st.tradeE1.entryPrice) * (double)st.tradeE1.tradeDir / st.tradeE1.initialRisk;
            string sign = (rRes > 0.0) ? "+" : "";
            string lbl = (st.tradeE1.subType == 1) ? "POL1-A" : "POL1-B";
            DrawSignal("P1_X_" + IntegerToString((long)exitT), exitT, cClose, 251, clrDarkOrange, StringFormat("%s %s%.1fR", lbl, sign, rRes), (st.tradeE1.tradeDir == 1), curATR);
            st.tradeE1.active = false;
            st.tradeE1.exitReason = 2; // Polarity change
            st.tradeE1.exitR = rRes;
            objChanged = true;
         }
         if(st.tradeD2.active)
         {
            color cPol2 = (st.tradeD2.tradeDir == 1) ? InpColorPol2Buy : InpColorPol2Sell;
            DrawHLineSegment("P2_SL_" + IntegerToString((long)st.tradeD2.entryTime), st.tradeD2.entryTime, exitT, st.tradeD2.slPrice, cPol2, STYLE_SOLID, 2, "SL POL2");
            double rRes = (cClose - st.tradeD2.entryPrice) * (double)st.tradeD2.tradeDir / st.tradeD2.initialRisk;
            string sign = (rRes > 0.0) ? "+" : "";
            DrawSignal("P2_X_" + IntegerToString((long)exitT), exitT, cClose, 251, clrDarkOrange, StringFormat("POL2 %s%.1fR", sign, rRes), (st.tradeD2.tradeDir == 1), curATR);
            st.tradeD2.active = false;
            st.tradeD2.exitReason = 2; // Polarity change
            st.tradeD2.exitR = rRes;
            objChanged = true;
         }

         st.prevExt = st.curExt; // Inherited fixed stop loss
         st.curExt  = (st.polState == 1) ? cHigh : cLow;

         // Reset setups & flags
         ZeroMemory(st.setupE1);
         ZeroMemory(st.setupD2);
         st.setupE1.extPrice = (st.polState == 1) ? cHigh : cLow;
         st.setupD2.extPrice = (st.polState == 1) ? cHigh : cLow;
         st.d2_vu = false; st.d2_profond = false; st.d2_realigne = false;
      }
      else
      {
         if(st.polState == 1)      st.curExt = MathMax(st.curExt, cHigh);
         else if(st.polState == -1) st.curExt = MathMin(st.curExt, cLow);
      }

      // Display Polarity Ribbon (1.1 -> 1.5)
      BufferPolLow[i]  = 1.1;
      BufferPolHigh[i] = 1.5;
      BufferPolColor[i] = (st.polState == 1) ? 1 : (st.polState == -1 ? 0 : 2);

      // Verrou et direction macro
      bool polFilterOK = true;
      if(filterActive)
      {
         if(!hasEnoughHistory) polFilterOK = false;
         else polFilterOK = st.macroUnlocked && (st.macroTrend == st.polState) && passCloud;
      }

      // D2 Flags Tracking : MA80 repasse sous MA1280 seule (sans condition sur MA320)
      bool strictAlign = (st.polState == 1) ? (val1 > val2 && val2 > val3 && val3 > val4)
                                           : (val1 < val2 && val2 < val3 && val3 < val4);
      bool deepPullback = (st.polState == 1) ? (val1 < val3)
                                             : (val1 > val3);

      if(strictAlign && !st.d2_profond) st.d2_vu = true;
      if(st.d2_vu && deepPullback)      { st.d2_profond = true; st.d2_realigne = false; }
      if(st.d2_profond && strictAlign)  st.d2_realigne = true;

      // Check SL Hits (E1 & D2)
      if(st.tradeE1.active && cTime > st.tradeE1.entryTime)
      {
         color cPol1 = (st.tradeE1.tradeDir == 1) ? ((st.tradeE1.subType == 1) ? InpColorPol1ABuy : InpColorPol1BBuy)
                                                  : ((st.tradeE1.subType == 1) ? InpColorPol1ASell : InpColorPol1BSell);
         string slTag = "P1_SL_" + IntegerToString((long)st.tradeE1.entryTime);
         DrawHLineSegment(slTag, st.tradeE1.entryTime, cTime, st.tradeE1.slPrice, cPol1, STYLE_SOLID, 2, "SL POL1");

         bool slHit = (st.tradeE1.tradeDir == 1) ? (cLow <= st.tradeE1.slPrice) : (cHigh >= st.tradeE1.slPrice);
         if(slHit)
         {
            double exitP = (st.tradeE1.tradeDir == 1) ? MathMin(cOpen, st.tradeE1.slPrice) : MathMax(cOpen, st.tradeE1.slPrice);
            string lbl = (st.tradeE1.subType == 1) ? "POL1-A" : "POL1-B";
            DrawSignal("P1_X_" + IntegerToString((long)cTime), cTime, exitP, 251, clrRed, lbl + " Stop -1.0R", (st.tradeE1.tradeDir == 1), curATR);
            st.tradeE1.active = false;
            st.tradeE1.exitReason = 1; // SL Hit
            st.tradeE1.exitR = -1.0;
            objChanged = true;
         }
      }

      if(st.tradeD2.active && cTime > st.tradeD2.entryTime)
      {
         color cPol2 = (st.tradeD2.tradeDir == 1) ? InpColorPol2Buy : InpColorPol2Sell; // Point 5
         string slTag = "P2_SL_" + IntegerToString((long)st.tradeD2.entryTime);
         DrawHLineSegment(slTag, st.tradeD2.entryTime, cTime, st.tradeD2.slPrice, cPol2, STYLE_SOLID, 2, "SL POL2");

         bool slHit = (st.tradeD2.tradeDir == 1) ? (cLow <= st.tradeD2.slPrice) : (cHigh >= st.tradeD2.slPrice);
         if(slHit)
         {
            double exitP = (st.tradeD2.tradeDir == 1) ? MathMin(cOpen, st.tradeD2.slPrice) : MathMax(cOpen, st.tradeD2.slPrice);
            DrawSignal("P2_X_" + IntegerToString((long)cTime), cTime, exitP, 251, clrRed, "POL2 Stop -1.0R", (st.tradeD2.tradeDir == 1), curATR);
            st.tradeD2.active = false;
            st.tradeD2.exitReason = 1; // Point 4: SL Hit
            st.tradeD2.exitR = -1.0;
            objChanged = true;
         }
      }

      // Mechanics for E1 and D2
      bool au_dessus = (st.polState == 1) ? (maFastVal > polTop && maSigVal > polTop)
                                          : (maFastVal < polBot && maSigVal < polBot);

      // --- Process E1 Pullback & Entry ---
      if(!au_dessus)
      {
         st.setupE1.freezeLevel = 0.0;
         st.setupE1.extPrice    = (st.polState == 1) ? cHigh : cLow;
         DeleteHLineSegment("P1_LVL_WAIT");
      }
      else
      {
         if(st.polState == 1)
         {
            if(maFastVal > maSigVal && st.setupE1.freezeLevel == 0.0) st.setupE1.extPrice = MathMax(st.setupE1.extPrice, cHigh);
            else if(maFastVal <= maSigVal && st.setupE1.freezeLevel == 0.0) { st.setupE1.freezeLevel = st.setupE1.extPrice; st.setupE1.freezeTime = cTime; }
         }
         else
         {
            if(maFastVal < maSigVal && st.setupE1.freezeLevel == 0.0) st.setupE1.extPrice = (st.setupE1.extPrice == 0.0) ? cLow : MathMin(st.setupE1.extPrice, cLow);
            else if(maFastVal >= maSigVal && st.setupE1.freezeLevel == 0.0) { st.setupE1.freezeLevel = st.setupE1.extPrice; st.setupE1.freezeTime = cTime; }
         }

         // E1 Entry Trigger (POL1-A / POL1-B)
         if(InpShowPOL && st.setupE1.freezeLevel > 0.0 && !st.tradeE1.active && st.setupE1.nbEntrees < 1 && polFilterOK && st.prevExt > 0.0)
         {
            // Déterminer POL1-A ou POL1-B
            int pol1Type = 0; // 1 = POL1-A, 2 = POL1-B
            if(filterActive && hasFiltVal)
            {
               if(st.polState == 1)
               {
                  if(val3 > val4 && val4 > fV)       pol1Type = 1; // POL1-A
                  else if(val4 > val3 && val3 > fV)  pol1Type = 2; // POL1-B
               }
               else if(st.polState == -1)
               {
                  if(val3 < val4 && val4 < fV)       pol1Type = 1; // POL1-A
                  else if(val4 < val3 && val3 < fV)  pol1Type = 2; // POL1-B
               }
            }
            else
            {
               // Filtre inactif ou 81920 indisponible : comparaison 1280 vs 5120
               if(st.polState == 1)
                  pol1Type = (val3 > val4) ? 1 : 2;
               else if(st.polState == -1)
                  pol1Type = (val3 < val4) ? 1 : 2;
            }

            bool typeEnabled = (pol1Type == 1 && InpEnablePOL1A) || (pol1Type == 2 && InpEnablePOL1B);
            bool dirAllowed  = (InpDirectionPOL == DIR_BOTH) || (InpDirectionPOL == DIR_BUY_ONLY && st.polState == 1) || (InpDirectionPOL == DIR_SELL_ONLY && st.polState == -1);

            if(pol1Type > 0 && typeEnabled && dirAllowed)
            {
               double stopSL = st.prevExt;
               bool trigger = (st.polState == 1) ? (cHigh > st.setupE1.freezeLevel) : (cLow < st.setupE1.freezeLevel);

               if(trigger)
               {
                  double entryP = (st.polState == 1) ? MathMax(cOpen, st.setupE1.freezeLevel) : MathMin(cOpen, st.setupE1.freezeLevel);
                  double slDist = MathAbs(entryP - stopSL);

                  if(slDist > 0 && (slDist / entryP) >= (InpMinSLPercent / 100.0) && ((st.polState == 1 && stopSL < entryP) || (st.polState == -1 && stopSL > entryP)))
                  {
                     st.tradeE1.active      = true;
                     st.tradeE1.tradeDir    = st.polState;
                     st.tradeE1.subType     = pol1Type;
                     st.tradeE1.entryTime   = cTime;
                     st.tradeE1.entryPrice  = entryP;
                     st.tradeE1.slPrice     = stopSL;
                     st.tradeE1.initialRisk = slDist;
                     st.setupE1.nbEntrees++;

                     color cPol;
                     if(pol1Type == 1)
                        cPol = (st.polState == 1) ? InpColorPol1ABuy : InpColorPol1ASell;
                     else
                        cPol = (st.polState == 1) ? InpColorPol1BBuy : InpColorPol1BSell;

                     string polName = (pol1Type == 1) ? "POL1-A" : "POL1-B";
                     int aCode  = (st.polState == 1) ? (pol1Type == 1 ? 233 : 241) : (pol1Type == 1 ? 234 : 242);
                     double markP = (st.polState == 1) ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
                     DrawSignal("P1_E_" + IntegerToString((long)cTime), cTime, markP, aCode, cPol, polName + (st.polState==1?" Achat ":" Vente ") + DoubleToString(entryP, _Digits), (st.polState == 1), curATR);

                     string slTag = "P1_SL_" + IntegerToString((long)cTime);
                     DrawHLineSegment(slTag, cTime, cTime, stopSL, cPol, STYLE_SOLID, 2, "SL " + polName);
                     DrawCustomText("P1_SL_TXT_" + IntegerToString((long)cTime), cTime, stopSL, polName + " SL " + DoubleToString(stopSL, _Digits), cPol, (st.polState==1?ANCHOR_LEFT_LOWER:ANCHOR_LEFT_UPPER));

                     DeleteHLineSegment("P1_LVL_WAIT");
                     objChanged = true;
                  }
                  else
                  {
                     double markP = (st.polState == 1) ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
                     DrawSignal("P1_IGN_" + IntegerToString((long)cTime), cTime, markP, 251, clrGray, "POL1 Ignoré", (st.polState == 1), curATR);
                     DeleteHLineSegment("P1_LVL_WAIT");
                     objChanged = true;
                  }
                  st.setupE1.freezeLevel = 0.0;
                  st.setupE1.extPrice    = (st.polState == 1) ? cHigh : cLow;
               }
               else
               {
                  color cPol = (pol1Type == 1) ? ((st.polState == 1) ? InpColorPol1ABuy : InpColorPol1ASell)
                                               : ((st.polState == 1) ? InpColorPol1BBuy : InpColorPol1BSell);
                  string polName = (pol1Type == 1) ? "POL1-A" : "POL1-B";
                  DrawHLineSegment("P1_LVL_WAIT", st.setupE1.freezeTime, cTime, st.setupE1.freezeLevel, cPol, STYLE_DOT, 1, polName + " Entrée si cassure: " + DoubleToString(st.setupE1.freezeLevel, _Digits));
               }
            }
         }
      }

      // --- Process D2 Pullback & Entry ---
      if(!au_dessus)
      {
         st.setupD2.freezeLevel = 0.0;
         st.setupD2.extPrice    = (st.polState == 1) ? cHigh : cLow;
         DeleteHLineSegment("P2_LVL_WAIT");
      }
      else
      {
         if(st.polState == 1)
         {
            if(maFastVal > maSigVal && st.setupD2.freezeLevel == 0.0) st.setupD2.extPrice = MathMax(st.setupD2.extPrice, cHigh);
            else if(maFastVal <= maSigVal && st.setupD2.freezeLevel == 0.0) { st.setupD2.freezeLevel = st.setupD2.extPrice; st.setupD2.freezeTime = cTime; }
         }
         else
         {
            if(maFastVal < maSigVal && st.setupD2.freezeLevel == 0.0) st.setupD2.extPrice = (st.setupD2.extPrice == 0.0) ? cLow : MathMin(st.setupD2.extPrice, cLow);
            else if(maFastVal >= maSigVal && st.setupD2.freezeLevel == 0.0) { st.setupD2.freezeLevel = st.setupD2.extPrice; st.setupD2.freezeTime = cTime; }
         }

         // Un seul POL2 par cycle de polarité
         if(InpShowPOL && InpEnablePOL2 && st.setupD2.freezeLevel > 0.0 && !st.tradeD2.active && st.setupD2.nbEntrees < 1 && polFilterOK && st.d2_profond && st.d2_realigne)
         {
            bool dirAllowed = (InpDirectionPOL == DIR_BOTH) || (InpDirectionPOL == DIR_BUY_ONLY && st.polState == 1) || (InpDirectionPOL == DIR_SELL_ONLY && st.polState == -1);
            if(dirAllowed)
            {
               double stopSL = (val3 + val4) / 2.0; // Milieu MA1280 + MA5120
               bool trigger = (st.polState == 1) ? (cHigh > st.setupD2.freezeLevel) : (cLow < st.setupD2.freezeLevel);

               if(trigger)
               {
                  double entryP = (st.polState == 1) ? MathMax(cOpen, st.setupD2.freezeLevel) : MathMin(cOpen, st.setupD2.freezeLevel);
                  double slDist = MathAbs(entryP - stopSL);

                  if(slDist > 0 && (slDist / entryP) >= (InpMinSLPercent / 100.0) && ((st.polState == 1 && stopSL < entryP) || (st.polState == -1 && stopSL > entryP)))
                  {
                     st.tradeD2.active      = true;
                     st.tradeD2.tradeDir    = st.polState;
                     st.tradeD2.subType     = 3; // POL2
                     st.tradeD2.entryTime   = cTime;
                     st.tradeD2.entryPrice  = entryP;
                     st.tradeD2.slPrice     = stopSL;
                     st.tradeD2.initialRisk = slDist;
                     st.setupD2.nbEntrees++;

                     st.d2_profond  = false;
                     st.d2_realigne = false;

                     color cPol2 = (st.polState == 1) ? InpColorPol2Buy : InpColorPol2Sell;
                     int aCode   = 221; // Diamond marker
                     double markP = (st.polState == 1) ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
                     DrawSignal("P2_E_" + IntegerToString((long)cTime), cTime, markP, aCode, cPol2, "POL2 " + (st.polState==1?"Achat ":"Vente ") + DoubleToString(entryP, _Digits), (st.polState == 1), curATR);

                     string slTag = "P2_SL_" + IntegerToString((long)cTime);
                     DrawHLineSegment(slTag, cTime, cTime, stopSL, cPol2, STYLE_SOLID, 2, "SL POL2");
                     DrawCustomText("P2_SL_TXT_" + IntegerToString((long)cTime), cTime, stopSL, "POL2 SL " + DoubleToString(stopSL, _Digits), cPol2, (st.polState==1?ANCHOR_LEFT_LOWER:ANCHOR_LEFT_UPPER));

                     DeleteHLineSegment("P2_LVL_WAIT");
                     objChanged = true;
                  }
                  else
                  {
                     double markP = (st.polState == 1) ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
                     DrawSignal("P2_IGN_" + IntegerToString((long)cTime), cTime, markP, 251, clrGray, "POL2 Ignoré", (st.polState == 1), curATR);
                     DeleteHLineSegment("P2_LVL_WAIT");
                     objChanged = true;
                  }
                  st.setupD2.freezeLevel = 0.0;
                  st.setupD2.extPrice    = (st.polState == 1) ? cHigh : cLow;
               }
               else
               {
                  color cPol2 = (st.polState == 1) ? InpColorPol2Buy : InpColorPol2Sell;
                  DrawHLineSegment("P2_LVL_WAIT", st.setupD2.freezeTime, cTime, st.setupD2.freezeLevel, cPol2, STYLE_DOT, 1, "POL2 Entrée si cassure: " + DoubleToString(st.setupD2.freezeLevel, _Digits));
               }
            }
         }
      }

      // ==============================================================
      // 2. SYSTÈME ALIGNEMENT (4 MOYENNES : 80 / 320 / 1280 / 5120)
      // ==============================================================
      int prevAliHold = st.aliRibbonState;
      int aliHoldSt   = prevAliHold;

      // Exit from green or red
      if(aliHoldSt == 1 && ((val1 < val3 && val2 < val3) || val3 < val4)) aliHoldSt = 0;
      else if(aliHoldSt == -1 && ((val1 > val3 && val2 > val3) || val3 > val4)) aliHoldSt = 0;

      bool aliStrictBull = (val1 > val2 && val2 > val3 && val3 > val4);
      bool aliStrictBear = (val1 < val2 && val2 < val3 && val3 < val4);

      if(aliHoldSt == 0)
      {
         if(aliStrictBull) aliHoldSt = 1;
         else if(aliStrictBear) aliHoldSt = -1;
      }

      st.aliRibbonState = aliHoldSt;
      BufferAliHold[i]  = (double)aliHoldSt;

      // Ruban Alignement (0.5 -> 0.9) : tracé uniquement si InpShowAliRibbon = true
      if(InpShowAliRibbon)
      {
         BufferAliLow[i]   = 0.5;
         BufferAliHigh[i]  = 0.9;
         BufferAliColor[i] = (aliHoldSt == 1) ? 0 : (aliHoldSt == -1 ? 1 : 2);
      }
      else
      {
         BufferAliLow[i]   = EMPTY_VALUE;
         BufferAliHigh[i]  = EMPTY_VALUE;
         BufferAliColor[i] = 2;
      }

      // Alignment Markers (variables *_p réutilisées)
      bool prevAliBull = (val1_p > val2_p && val2_p > val3_p && val3_p > val4_p);
      bool prevAliBear = (val1_p < val2_p && val2_p < val3_p && val3_p < val4_p);
      bool isNewAliBull = (aliStrictBull && !prevAliBull);
      bool isNewAliBear = (aliStrictBear && !prevAliBear);

      if(InpShowAlignMarks)
      {
         bool isAliStart = (aliHoldSt != prevAliHold && (aliHoldSt == 1 || aliHoldSt == -1));
         if(isAliStart)
         {
            bool isCross = (aliHoldSt == 1) ? (val3_p <= val4_p) : (val3_p >= val4_p);
            if(isCross) BufferCross1280[i] = 1.05;
            else        BufferContinuation[i] = 1.05;
         }
      }

      // Alignment Virtual Trade Engine
      if(InpShowAliSignals)
      {
         bool dirAllowed = (InpDirectionALI == DIR_BOTH) || (InpDirectionALI == DIR_BUY_ONLY && aliHoldSt == 1) || (InpDirectionALI == DIR_SELL_ONLY && aliHoldSt == -1);

         if(!st.tradeALI.active)
         {
            if(isNewAliBull && st.aliArmState == 0 && dirAllowed)
            {
               st.aliArmState    = 1;
               st.aliExtPrice    = cHigh;
               st.aliFreezeLevel = 0.0;
            }
            else if(isNewAliBear && st.aliArmState == 0 && dirAllowed)
            {
               st.aliArmState    = -1;
               st.aliExtPrice    = cLow;
               st.aliFreezeLevel = 0.0;
            }

            // Cancellation
            if(st.aliArmState == 1 && !aliStrictBull) { st.aliArmState = 0; st.aliFreezeLevel = 0.0; DeleteHLineSegment("AL_LVL_WAIT"); }
            if(st.aliArmState == -1 && !aliStrictBear) { st.aliArmState = 0; st.aliFreezeLevel = 0.0; DeleteHLineSegment("AL_LVL_WAIT"); }

            // Pullback
            if(st.aliArmState == 1)
            {
               if(maFastVal > maSigVal && st.aliFreezeLevel == 0.0) st.aliExtPrice = MathMax(st.aliExtPrice, cHigh);
               else if(maFastVal <= maSigVal && st.aliFreezeLevel == 0.0) { st.aliFreezeLevel = st.aliExtPrice; st.aliFreezeTime = cTime; }

               if(st.aliFreezeLevel > 0.0)
               {
                  double plannedSL = (val3 + val4) / 2.0;
                  if(cHigh > st.aliFreezeLevel)
                  {
                     bool passFilt = (!filterActive) ? true : (st.macroUnlocked && (st.macroTrend == 1) && passCloud);

                     if(!passFilt)
                     {
                        double markP = cLow - InpPriceMarkOffsetATR * curATR;
                        DrawSignal("AL_IGN_" + IntegerToString((long)cTime), cTime, markP, 251, clrGray, isFrench ? "ALI Bloqué" : "ALI Blocked", true, curATR);
                        DeleteHLineSegment("AL_LVL_WAIT");
                        objChanged = true;
                     }
                     else
                     {
                        double entryP = MathMax(cOpen, st.aliFreezeLevel);
                        double slDist = entryP - plannedSL;
                        if(plannedSL < entryP && (slDist / entryP) >= (InpMinSLPercent / 100.0))
                        {
                           st.tradeALI.active      = true;
                           st.tradeALI.tradeDir    = 1;
                           st.tradeALI.subType     = 4;
                           st.tradeALI.entryTime   = cTime;
                           st.tradeALI.entryPrice  = entryP;
                           st.tradeALI.slPrice     = plannedSL;
                           st.tradeALI.initialRisk = slDist;

                           color cAli = InpColorAliBuy;
                           double markP = cLow - InpPriceMarkOffsetATR * curATR;
                           DrawSignal("AL_E_" + IntegerToString((long)cTime), cTime, markP, 233, cAli, "ALI Achat " + DoubleToString(entryP, _Digits), true, curATR);

                           string slTag = "AL_SL_" + IntegerToString((long)cTime);
                           DrawHLineSegment(slTag, cTime, cTime, plannedSL, cAli, STYLE_SOLID, 2, "SL ALI");
                           DrawCustomText("AL_SL_TXT_" + IntegerToString((long)cTime), cTime, plannedSL, "ALI SL " + DoubleToString(plannedSL, _Digits), cAli, ANCHOR_LEFT_LOWER);
                           DeleteHLineSegment("AL_LVL_WAIT");
                           objChanged = true;
                        }
                        else
                        {
                           double markP = cLow - InpPriceMarkOffsetATR * curATR;
                           DrawSignal("AL_IGN_" + IntegerToString((long)cTime), cTime, markP, 251, clrGray, "ALI Ignoré", true, curATR);
                           DeleteHLineSegment("AL_LVL_WAIT");
                           objChanged = true;
                        }
                     }
                     st.aliArmState = 0; st.aliFreezeLevel = 0.0;
                  }
                  else
                  {
                     DrawHLineSegment("AL_LVL_WAIT", st.aliFreezeTime, cTime, st.aliFreezeLevel, InpColorAliBuy, STYLE_DOT, 1, "ALI Entrée si cassure: " + DoubleToString(st.aliFreezeLevel, _Digits));
                  }
               }
            }
            else if(st.aliArmState == -1)
            {
               if(maFastVal < maSigVal && st.aliFreezeLevel == 0.0) st.aliExtPrice = (st.aliExtPrice == 0.0) ? cLow : MathMin(st.aliExtPrice, cLow);
               else if(maFastVal >= maSigVal && st.aliFreezeLevel == 0.0) { st.aliFreezeLevel = st.aliExtPrice; st.aliFreezeTime = cTime; }

               if(st.aliFreezeLevel > 0.0)
               {
                  double plannedSL = (val3 + val4) / 2.0;
                  if(cLow < st.aliFreezeLevel)
                  {
                     bool passFilt = (!filterActive) ? true : (st.macroUnlocked && (st.macroTrend == -1) && passCloud);

                     if(!passFilt)
                     {
                        double markP = cHigh + InpPriceMarkOffsetATR * curATR;
                        DrawSignal("AL_IGN_" + IntegerToString((long)cTime), cTime, markP, 251, clrGray, isFrench ? "ALI Bloqué" : "ALI Blocked", false, curATR);
                        DeleteHLineSegment("AL_LVL_WAIT");
                        objChanged = true;
                     }
                     else
                     {
                        double entryP = MathMin(cOpen, st.aliFreezeLevel);
                        double slDist = plannedSL - entryP;
                        if(plannedSL > entryP && (slDist / entryP) >= (InpMinSLPercent / 100.0))
                        {
                           st.tradeALI.active      = true;
                           st.tradeALI.tradeDir    = -1;
                           st.tradeALI.subType     = 4;
                           st.tradeALI.entryTime   = cTime;
                           st.tradeALI.entryPrice  = entryP;
                           st.tradeALI.slPrice     = plannedSL;
                           st.tradeALI.initialRisk = slDist;

                           color cAli = InpColorAliSell;
                           double markP = cHigh + InpPriceMarkOffsetATR * curATR;
                           DrawSignal("AL_E_" + IntegerToString((long)cTime), cTime, markP, 234, cAli, "ALI Vente " + DoubleToString(entryP, _Digits), false, curATR);

                           string slTag = "AL_SL_" + IntegerToString((long)cTime);
                           DrawHLineSegment(slTag, cTime, cTime, plannedSL, cAli, STYLE_SOLID, 2, "SL ALI");
                           DrawCustomText("AL_SL_TXT_" + IntegerToString((long)cTime), cTime, plannedSL, "ALI SL " + DoubleToString(plannedSL, _Digits), cAli, ANCHOR_LEFT_UPPER);
                           DeleteHLineSegment("AL_LVL_WAIT");
                           objChanged = true;
                        }
                        else
                        {
                           double markP = cHigh + InpPriceMarkOffsetATR * curATR;
                           DrawSignal("AL_IGN_" + IntegerToString((long)cTime), cTime, markP, 251, clrGray, "ALI Ignoré", false, curATR);
                           DeleteHLineSegment("AL_LVL_WAIT");
                           objChanged = true;
                        }
                     }
                     st.aliArmState = 0; st.aliFreezeLevel = 0.0;
                  }
                  else
                  {
                     DrawHLineSegment("AL_LVL_WAIT", st.aliFreezeTime, cTime, st.aliFreezeLevel, InpColorAliSell, STYLE_DOT, 1, "ALI Entrée si cassure: " + DoubleToString(st.aliFreezeLevel, _Digits));
                  }
               }
            }
         }
         else // Trade ALI active
         {
            // CORRECTION 5 : Couleur constante SL ALI
            color cAli = (st.tradeALI.tradeDir == 1) ? InpColorAliBuy : InpColorAliSell;
            string slTag = "AL_SL_" + IntegerToString((long)st.tradeALI.entryTime);
            DrawHLineSegment(slTag, st.tradeALI.entryTime, cTime, st.tradeALI.slPrice, cAli, STYLE_SOLID, 2, "SL ALI");

            bool slHit = (cTime > st.tradeALI.entryTime) ? ((st.tradeALI.tradeDir == 1) ? (cLow <= st.tradeALI.slPrice) : (cHigh >= st.tradeALI.slPrice)) : false;
            bool ribbonExit = (st.tradeALI.tradeDir == 1) ? (aliHoldSt <= 0) : (aliHoldSt >= 0);

            if(slHit)
            {
               double exitP = (st.tradeALI.tradeDir == 1) ? MathMin(cOpen, st.tradeALI.slPrice) : MathMax(cOpen, st.tradeALI.slPrice);
               DrawSignal("AL_X_" + IntegerToString((long)cTime), cTime, exitP, 251, clrRed, "ALI Stop -1.0R", (st.tradeALI.tradeDir == 1), curATR);
               st.tradeALI.active = false;
               st.tradeALI.exitReason = 1; // SL
               st.tradeALI.exitR = -1.0;
               objChanged = true;
            }
            else if(ribbonExit)
            {
               double exitP = cClose;
               double rRes  = (exitP - st.tradeALI.entryPrice) * (double)st.tradeALI.tradeDir / st.tradeALI.initialRisk;
               string sign  = (rRes > 0.0) ? "+" : "";
               DrawSignal("AL_X_" + IntegerToString((long)cTime), cTime, exitP, 251, clrOrange, StringFormat("ALI %s%.1fR", sign, rRes), (st.tradeALI.tradeDir == 1), curATR);
               st.tradeALI.active = false;
               
               // Distinction de cause : pullback profond vs croisement 1280-5120
               bool deepCross = (val3 < val4 && st.tradeALI.tradeDir == 1) || (val3 > val4 && st.tradeALI.tradeDir == -1);
               st.tradeALI.exitReason = deepCross ? 4 : 3;
               st.tradeALI.exitR = rRes;
               objChanged = true;
            }
         }
      }

      lastMacroUnlocked = st.macroUnlocked;
      lastMacroTrend    = st.macroTrend;
      g_stateHistory[i] = st;
   }

   // ==============================================================
   // SUBWINDOW STATUS LINES (L1: Polarity, L2: Alignment)
   // ==============================================================
   FullState curSt = g_stateHistory[rates_total - 1];

   // 1. Line 1: Polarity
   color colL1 = (curSt.polState == 1) ? clrLimeGreen : (curSt.polState == -1 ? clrCrimson : clrDimGray);
   string txtL1 = "";

   if(curSt.tradeE1.active && curSt.tradeD2.active)
   {
      double r1 = (close[rates_total-1] - curSt.tradeE1.entryPrice) * (double)curSt.tradeE1.tradeDir / curSt.tradeE1.initialRisk;
      double r2 = (close[rates_total-1] - curSt.tradeD2.entryPrice) * (double)curSt.tradeD2.tradeDir / curSt.tradeD2.initialRisk;
      string p1Lbl = (curSt.tradeE1.subType == 1) ? "POL1-A" : "POL1-B";
      txtL1 = StringFormat("POL: %s %s%.1fR | POL2 %s%.1fR", p1Lbl, (r1>0?"+":""), r1, (r2>0?"+":""), r2);
   }
   else if(curSt.tradeE1.active)
   {
      double r1 = (close[rates_total-1] - curSt.tradeE1.entryPrice) * (double)curSt.tradeE1.tradeDir / curSt.tradeE1.initialRisk;
      string p1Lbl = (curSt.tradeE1.subType == 1) ? "POL1-A" : "POL1-B";
      txtL1 = StringFormat("POL: %s %s | SL %s | %s%.1fR", p1Lbl, DoubleToString(curSt.tradeE1.entryPrice, _Digits), DoubleToString(curSt.tradeE1.slPrice, _Digits), (r1>0?"+":""), r1);
   }
   else if(curSt.tradeD2.active)
   {
      double r2 = (close[rates_total-1] - curSt.tradeD2.entryPrice) * (double)curSt.tradeD2.tradeDir / curSt.tradeD2.initialRisk;
      txtL1 = StringFormat("POL: POL2 %s | SL %s | %s%.1fR", DoubleToString(curSt.tradeD2.entryPrice, _Digits), DoubleToString(curSt.tradeD2.slPrice, _Digits), (r2>0?"+":""), r2);
   }
   else if(curSt.polState != 0)
   {
      int lastK = rates_total - 1 - base_idx;
      double curV3 = a3[lastK];
      double curV4 = a4[lastK];
      double curFV = (filtCopied && ArraySize(mFilt) > lastK) ? mFilt[lastK] : 0.0;

      // Evaluation statut POL1
      int p1Type = 0;
      if(filterActive && curFV > 0.0 && curFV != EMPTY_VALUE)
      {
         if(curSt.polState == 1)
         {
            if(curV3 > curV4 && curV4 > curFV)      p1Type = 1;
            else if(curV4 > curV3 && curV3 > curFV) p1Type = 2;
         }
         else if(curSt.polState == -1)
         {
            if(curV3 < curV4 && curV4 < curFV)      p1Type = 1;
            else if(curV4 < curV3 && curV3 < curFV) p1Type = 2;
         }
      }
      else
      {
         if(curSt.polState == 1)
            p1Type = (curV3 > curV4) ? 1 : 2;
         else if(curSt.polState == -1)
            p1Type = (curV3 < curV4) ? 1 : 2;
      }

      bool wrongSide81920 = false;
      if(filterActive && curFV > 0.0 && curFV != EMPTY_VALUE)
      {
         if(curSt.polState == 1 && curV3 <= curFV) wrongSide81920 = true;
         if(curSt.polState == -1 && curV3 >= curFV) wrongSide81920 = true;
      }

      bool cloudBlocked = false;
      if(filterActive && midCopied && curFV > 0.0 && curFV != EMPTY_VALUE)
      {
         double mid = mMid[lastK];
         int kx = rates_total - 1 - base_x;
         if(mid > 0.0 && mid != EMPTY_VALUE && kx - InpHybridSlope >= 0)
         {
            double cLo = MathMin(mid, curFV), cHi = MathMax(mid, curFV);
            if(curV4 > cLo && curV4 < cHi)
            {
               double slope = a4x[kx] - a4x[kx - InpHybridSlope];
               if(curSt.polState == 1 && !(close[rates_total-1] > curV4 && curV3 > curV4 && slope > 0.0)) cloudBlocked = true;
               if(curSt.polState == -1 && !(close[rates_total-1] < curV4 && curV3 < curV4 && slope < 0.0)) cloudBlocked = true;
            }
         }
      }

      bool p1Enabled = (p1Type == 1 && InpEnablePOL1A) || (p1Type == 2 && InpEnablePOL1B);

      if(filterActive && !hasEnoughHistory)
         txtL1 = isFrench ? "POL: Historique insuffisant" : "POL: Not enough history";
      else if(filterActive && (!lastMacroUnlocked || lastMacroTrend != curSt.polState))
         txtL1 = isFrench ? "POL: Verrou macro bloque" : "POL: Macro lock blocks";
      else if(wrongSide81920)
         txtL1 = isFrench ? "POL: POL1 interdit (1280 / 81920)" : "POL: POL1 forbidden (1280 / 81920)";
      else if(cloudBlocked)
         txtL1 = isFrench ? "POL: Bloqué par le cloud 20480/81920" : "POL: Blocked by cloud 20480/81920";
      else if(curSt.setupE1.freezeLevel > 0.0 && curSt.setupE1.nbEntrees < 1 && p1Type > 0 && p1Enabled)
      {
         string p1Lbl = (p1Type == 1) ? "POL1-A" : "POL1-B";
         txtL1 = StringFormat("POL: %s cassure %s | SL %s", p1Lbl, DoubleToString(curSt.setupE1.freezeLevel, _Digits), DoubleToString(curSt.prevExt, _Digits));
      }
      else if(curSt.setupD2.freezeLevel > 0.0 && curSt.setupD2.nbEntrees < 1 && InpEnablePOL2 && curSt.d2_profond && curSt.d2_realigne)
      {
         double d2SL = (curV3 + curV4) / 2.0;
         txtL1 = StringFormat("POL: POL2 cassure %s | SL %s", DoubleToString(curSt.setupD2.freezeLevel, _Digits), DoubleToString(d2SL, _Digits));
      }
      else
         txtL1 = isFrench ? StringFormat("POL: %s, attente pullback 5/20", (curSt.polState==1?"Haussière":"Vendeuse"))
                          : StringFormat("POL: %s, waiting 5/20 pullback", (curSt.polState==1?"Bullish":"Bearish"));
   }
   else
   {
      txtL1 = isFrench ? "POL: Attente polarité | Neutre" : "POL: Waiting polarity | Neutral";
   }

   // 2. Line 2: Macro Trend Lock & Alignment
   color colL2 = clrDimGray;
   string txtL2 = "";

   if(!filterActive)
   {
      colL2 = clrDimGray;
      txtL2 = isFrench ? "MACRO: filtre désactivé" : "MACRO: filter off";
   }
   else if(!hasEnoughHistory)
   {
      colL2 = clrOrangeRed;
      txtL2 = isFrench ? "MACRO: historique insuffisant (81920 bougies requises)"
                       : "MACRO: not enough history (81920 bars required)";
   }
   else if(!lastMacroUnlocked)
   {
      colL2 = clrDimGray;
      txtL2 = isFrench ? StringFormat("MACRO: VERROUILLÉ (%s) | Attente 1280/5120", (lastMacroTrend==1?"Acheteur":"Vendeur"))
                       : StringFormat("MACRO: LOCKED (%s) | Waiting 1280/5120", (lastMacroTrend==1?"Bullish":"Bearish"));
   }
   else
   {
      colL2 = (lastMacroTrend == 1) ? clrLimeGreen : clrCrimson;
      txtL2 = isFrench ? StringFormat("MACRO: DÉVERROUILLÉ (%s)", (lastMacroTrend==1?"Acheteur":"Vendeur"))
                       : StringFormat("MACRO: UNLOCKED (%s)", (lastMacroTrend==1?"Bullish":"Bearish"));
   }

   RenderStackedStatus(txtL1, txtL2, colL1, colL2);

   if(objChanged) ChartRedraw(0);

   // ==============================================================
   // ALERTES SUR BARRE CLÔTURÉE
   // ==============================================================
   if(InpAlerts && rates_total > 2 && prev_calculated > 0)
   {
      int lastClosedBar = rates_total - 2;
      datetime barTime  = time[lastClosedBar];

      if(barTime != lastAlertTime)
      {
         FullState stClosed = g_stateHistory[lastClosedBar];
         FullState stPrior  = g_stateHistory[lastClosedBar - 1];
         string tfStr = EnumToString(_Period);

         // 1. Déverrouillage de la Tendance Longue
         if(stClosed.unlockTrigger != 0)
         {
            string alertMsg = isFrench ? StringFormat("[MACRO] Tendance Longue Déverrouillée -> %s", (stClosed.unlockTrigger==1?"ACHAT":"VENTE"))
                                       : StringFormat("[MACRO] Macro Trend Unlocked -> %s", (stClosed.unlockTrigger==1?"BUY":"SELL"));
            string fullAlert = StringFormat("%s [%s] [%s]", alertMsg, _Symbol, tfStr);
            Alert(fullAlert);
            if(InpEnablePush) SendNotification(fullAlert);
         }

         // 2. Changement de Polarité
         if(stClosed.polState != stPrior.polState && stPrior.polState != 0)
         {
            string alertMsg = isFrench ? StringFormat("[POL] Inversion de Polarité -> %s", (stClosed.polState==1?"Acheteuse":"Vendeuse"))
                                       : StringFormat("[POL] Polarity Reversal -> %s", (stClosed.polState==1?"Bullish":"Bearish"));
            string fullAlert = StringFormat("%s [%s] [%s]", alertMsg, _Symbol, tfStr);
            Alert(fullAlert);
            if(InpEnablePush) SendNotification(fullAlert);
         }

         // 3. POL1 (POL1-A / POL1-B) Sorties & Entrées
         string p1Name = (stClosed.tradeE1.subType == 1) ? "POL1-A" : "POL1-B";
         if(stClosed.tradeE1.exitReason != 0)
         {
            string alertMsg = "";
            if(stClosed.tradeE1.exitReason == 1)
               alertMsg = StringFormat("[%s] Stop -1.0R sur %s [%s]", p1Name, _Symbol, tfStr);
            else if(stClosed.tradeE1.exitReason == 2)
               alertMsg = StringFormat("[%s] Sortie %+.1fR sur %s [%s]", p1Name, stClosed.tradeE1.exitR, _Symbol, tfStr);

            if(alertMsg != "")
            {
               Alert(alertMsg);
               if(InpEnablePush) SendNotification(alertMsg);
            }
         }
         if(stClosed.tradeE1.active && (!stPrior.tradeE1.active || stClosed.tradeE1.entryTime != stPrior.tradeE1.entryTime))
         {
            string alertMsg = StringFormat("[%s] Signal %s %s | SL: %s [%s] [%s]", p1Name, (stClosed.tradeE1.tradeDir==1?"ACHAT":"VENTE"), DoubleToString(stClosed.tradeE1.entryPrice, _Digits), DoubleToString(stClosed.tradeE1.slPrice, _Digits), _Symbol, tfStr);
            Alert(alertMsg);
            if(InpEnablePush) SendNotification(alertMsg);
         }

         // 4. POL2 Sorties & Entrées
         if(stClosed.tradeD2.exitReason != 0)
         {
            string alertMsg = "";
            if(stClosed.tradeD2.exitReason == 1)
               alertMsg = StringFormat("[POL2] Stop -1.0R sur %s [%s]", _Symbol, tfStr);
            else if(stClosed.tradeD2.exitReason == 2)
               alertMsg = StringFormat("[POL2] Sortie %+.1fR sur %s [%s]", stClosed.tradeD2.exitR, _Symbol, tfStr);

            if(alertMsg != "")
            {
               Alert(alertMsg);
               if(InpEnablePush) SendNotification(alertMsg);
            }
         }
         if(stClosed.tradeD2.active && (!stPrior.tradeD2.active || stClosed.tradeD2.entryTime != stPrior.tradeD2.entryTime))
         {
            string alertMsg = StringFormat("[POL2] Signal %s %s | SL: %s [%s] [%s]", (stClosed.tradeD2.tradeDir==1?"ACHAT":"VENTE"), DoubleToString(stClosed.tradeD2.entryPrice, _Digits), DoubleToString(stClosed.tradeD2.slPrice, _Digits), _Symbol, tfStr);
            Alert(alertMsg);
            if(InpEnablePush) SendNotification(alertMsg);
         }

         // 5. ALI Sorties & Entrées
         if(InpShowAliSignals)
         {
            if(stClosed.tradeALI.exitReason != 0)
            {
               string alertMsg = "";
               if(stClosed.tradeALI.exitReason == 1)
                  alertMsg = StringFormat("[ALI] Stop -1.0R sur %s [%s]", _Symbol, tfStr);
               else if(stClosed.tradeALI.exitReason == 3)
                  alertMsg = isFrench ? StringFormat("[ALI] Sortie ruban orange (pullback profond) %+.1fR sur %s [%s]", stClosed.tradeALI.exitR, _Symbol, tfStr)
                                      : StringFormat("[ALI] Exit orange ribbon (deep pullback) %+.1fR on %s [%s]", stClosed.tradeALI.exitR, _Symbol, tfStr);
               else if(stClosed.tradeALI.exitReason == 4)
                  alertMsg = isFrench ? StringFormat("[ALI] Sortie ruban orange (croisement 1280-5120) %+.1fR sur %s [%s]", stClosed.tradeALI.exitR, _Symbol, tfStr)
                                      : StringFormat("[ALI] Exit orange ribbon (1280-5120 cross) %+.1fR on %s [%s]", stClosed.tradeALI.exitR, _Symbol, tfStr);

               if(alertMsg != "")
               {
                  Alert(alertMsg);
                  if(InpEnablePush) SendNotification(alertMsg);
               }
            }
            if(stClosed.tradeALI.active && (!stPrior.tradeALI.active || stClosed.tradeALI.entryTime != stPrior.tradeALI.entryTime))
            {
               string alertMsg = StringFormat("[ALI] Signal %s %s | SL: %s [%s] [%s]", (stClosed.tradeALI.tradeDir==1?"ACHAT":"VENTE"), DoubleToString(stClosed.tradeALI.entryPrice, _Digits), DoubleToString(stClosed.tradeALI.slPrice, _Digits), _Symbol, tfStr);
               Alert(alertMsg);
               if(InpEnablePush) SendNotification(alertMsg);
            }
         }

         lastAlertTime = barTime;
      }
   }

   return rates_total;
}
//+------------------------------------------------------------------+
