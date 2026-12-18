//+------------------------------------------------------------------+
//|                               Paolo_LiveStream_ProfitHUD.mq5     |
//|                   Copyright 2026, Vogel Sessien Paolo BASSO     |
//|                     https://www.mql5.com/en/users/vogelpaolo     |
//+------------------------------------------------------------------+
// Le 'jour' (profit du jour, score) commence à minuit heure du serveur du broker.
#property copyright "Vogel Sessien Paolo BASSO"
#property link      "https://www.mql5.com/en/users/vogelpaolo"
#property version   "1.30"
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- Énumération pour la Langue d'Affichage
enum ENUM_HUD_LANG
{
   LANG_BILINGUAL = 0, // Bilingue (FR / EN) - Idéal Stream Mixte
   LANG_EN        = 1, // English Only
   LANG_FR        = 2  // Français Uniquement
};

//+------------------------------------------------------------------+
//| Paramètres d'Entrée                                              |
//+------------------------------------------------------------------+
input group "=== 0. Langue du Live Stream ==="
input ENUM_HUD_LANG      InpLanguage         = LANG_BILINGUAL;    // Choix de la Langue

input group "=== 1. Position & Style du Widget ==="
input ENUM_BASE_CORNER   InpCorner           = CORNER_LEFT_UPPER; // Coin d'affichage (Haut à Gauche)
input int                InpXDistance        = 20;                // Marge Horizontale (pixels)
input int                InpYDistance        = 25;                // Marge Verticale (pixels)
input int                InpMainFontSize     = 18;                // Taille du P&L en direct (16 à 22)
input color              InpCardBgColor      = C'14,14,18';       // Fond du Widget (Sombre pro)
input color              InpCardBorderColor  = C'40,40,50';       // Bordure du Widget

input group "=== 2. Options Live Stream & Actif ==="
input bool               InpShowSymbol       = true;              // [✔] Afficher la Paire & Timeframe (ex: XAUUSD • M1) ?
input bool               InpShowDailyProfit  = true;              // [✔] Afficher le profit déjà encaissé aujourd'hui ?
input bool               InpShowSessionStats = true;              // [✔] Afficher le score (Wins/Losses) ?
input bool               InpShowBalance      = false;             // [ ] Afficher le solde total ? (false = Masqué pour stream)

// Noms uniques des objets graphiques
string pfx = "PaoloLive_";
string objBG, objSymbol, objTitle, objFloating, objDailyProfit, objStats, objBalance;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   objBG          = pfx + "BG";
   objSymbol      = pfx + "Symbol";
   objTitle       = pfx + "Title";
   objFloating    = pfx + "Floating";
   objDailyProfit = pfx + "DailyProfit";
   objStats       = pfx + "Stats";
   objBalance     = pfx + "Balance";

   CleanUp();
   EventSetTimer(1); // Rafraîchissement chaque seconde
   UpdateDashboard();

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   CleanUp();
   ChartRedraw();
}

//+------------------------------------------------------------------+
//| Nettoyer les objets                                              |
//+------------------------------------------------------------------+
void CleanUp()
{
   ObjectsDeleteAll(0, pfx);
}

//+------------------------------------------------------------------+
//| Calcul du profit réalisé aujourd'hui (depuis 00:00)              |
//+------------------------------------------------------------------+
void GetTodayStats(double &outProfit, int &outWins, int &outLosses)
{
   outProfit = 0.0;
   outWins   = 0;
   outLosses = 0;

   datetime now = TimeCurrent();
   MqlDateTime dt;
   TimeToStruct(now, dt);
   dt.hour = 0; dt.min = 0; dt.sec = 0;
   datetime startOfDay = StructToTime(dt);

   if(!HistorySelect(startOfDay, now))
      return;

   ulong  posIds[];
   double posNets[];
   int count = 0;

   int deals = HistoryDealsTotal();
   for(int i = 0; i < deals; i++)
   {
      ulong ticket = HistoryDealGetTicket(i);
      if(ticket > 0)
      {
         long entry = HistoryDealGetInteger(ticket, DEAL_ENTRY);
         if(entry == DEAL_ENTRY_OUT || entry == DEAL_ENTRY_INOUT)
         {
            ulong posId = (ulong)HistoryDealGetInteger(ticket, DEAL_POSITION_ID);
            double p = HistoryDealGetDouble(ticket, DEAL_PROFIT);
            double c = HistoryDealGetDouble(ticket, DEAL_COMMISSION);
            double s = HistoryDealGetDouble(ticket, DEAL_SWAP);
            double f = HistoryDealGetDouble(ticket, DEAL_FEE);
            double net = p + c + s + f;

            int foundIdx = -1;
            for(int j = 0; j < count; j++)
            {
               if(posIds[j] == posId)
               {
                  foundIdx = j;
                  break;
               }
            }

            if(foundIdx >= 0)
            {
               posNets[foundIdx] += net;
            }
            else
            {
               ArrayResize(posIds, count + 1);
               ArrayResize(posNets, count + 1);
               posIds[count] = posId;
               posNets[count] = net;
               count++;
            }
         }
      }
   }

   for(int k = 0; k < count; k++)
   {
      outProfit += posNets[k];
      if(posNets[k] > 0.0)
         outWins++;
      else if(posNets[k] < 0.0)
         outLosses++;
   }
}

//+------------------------------------------------------------------+
//| Création / Mise à jour d'un texte simple                         |
//+------------------------------------------------------------------+
void SetLabel(string name, string text, int x, int y, int size, color clr, bool bold = false)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetString(0, name, OBJPROP_FONT, bold ? "Segoe UI Bold" : "Segoe UI");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, size);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
}

//+------------------------------------------------------------------+
//| Mise à jour du Dashboard                                         |
//+------------------------------------------------------------------+
void UpdateDashboard()
{
   double floatingPL = AccountInfoDouble(ACCOUNT_PROFIT);

   double todayProfit = 0.0;
   int wins = 0, losses = 0;
   GetTodayStats(todayProfit, wins, losses);

   string currency = AccountInfoString(ACCOUNT_CURRENCY);
   if(currency == "USD") currency = "$";
   else if(currency == "EUR") currency = "€";

   // ==============================================================
   // TEXTES DYNAMIQUES SELON LA LANGUE
   // ==============================================================
   string txtHeader  = "";
   string txtDaily   = "";
   string txtScore   = "";
   string txtBalance = "";

   if(InpLanguage == LANG_BILINGUAL)
   {
      txtHeader  = "LIVE P&L • EN DIRECT";
      txtDaily   = "Today | Jour :";
      txtScore   = "Score / Ratio :";
      txtBalance = "Balance / Solde :";
   }
   else if(InpLanguage == LANG_EN)
   {
      txtHeader  = "LIVE P&L (OPEN)";
      txtDaily   = "Daily Profit :";
      txtScore   = "Score :";
      txtBalance = "Balance :";
   }
   else // LANG_FR
   {
      txtHeader  = "P&L EN COURS";
      txtDaily   = "Profit du Jour :";
      txtScore   = "Score Session :";
      txtBalance = "Solde Total :";
   }

   // Formatage du Timeframe (ex: PERIOD_M1 -> M1)
   string tfStr = StringSubstr(EnumToString(_Period), 7);
   string symStr = StringFormat("%s • %s", _Symbol, tfStr);

   // Dimensions de la boîte
   int boxWidth  = (InpLanguage == LANG_BILINGUAL) ? 260 : 235;
   int boxHeight = 85;
   if(InpShowSymbol)       boxHeight += 20;
   if(InpShowDailyProfit)  boxHeight += 22;
   if(InpShowSessionStats) boxHeight += 22;
   if(InpShowBalance)      boxHeight += 22;

   // 1. Fond du Widget
   if(ObjectFind(0, objBG) < 0)
   {
      ObjectCreate(0, objBG, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, objBG, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, objBG, OBJPROP_XDISTANCE, InpXDistance);
      ObjectSetInteger(0, objBG, OBJPROP_YDISTANCE, InpYDistance);
      ObjectSetInteger(0, objBG, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, objBG, OBJPROP_WIDTH, 2);
      ObjectSetInteger(0, objBG, OBJPROP_SELECTABLE, false);
   }
   ObjectSetInteger(0, objBG, OBJPROP_XSIZE, boxWidth);
   ObjectSetInteger(0, objBG, OBJPROP_YSIZE, boxHeight);
   ObjectSetInteger(0, objBG, OBJPROP_BGCOLOR, InpCardBgColor);
   ObjectSetInteger(0, objBG, OBJPROP_COLOR, InpCardBorderColor);

   int yOffset = InpYDistance + 10;
   int xOffset = InpXDistance + 14;

   // 2. EN-TÊTE : PAIRE & TIMEFRAME (ex: XAUUSD • M1 en doré)
   if(InpShowSymbol)
   {
      SetLabel(objSymbol, symStr, xOffset, yOffset, 10, clrGold, true);
      yOffset += 18;
   }
   else ObjectDelete(0, objSymbol);

   // 3. Titre du Mode Stream
   SetLabel(objTitle, txtHeader, xOffset, yOffset, 8, clrDarkGray, true);
   yOffset += 18;

   // 4. EN HAUT : P&L FLOTTANT EN DIRECT (GRAND CHIFFRE QUI BOUGE)
   string fSign = (floatingPL > 0) ? "+" : "";
   string floatStr = StringFormat("%s%s%.2f", fSign, currency, floatingPL);
   color floatColor = (floatingPL > 0) ? clrLime : ((floatingPL < 0) ? clrRed : clrWhite);
   SetLabel(objFloating, floatStr, xOffset, yOffset, InpMainFontSize, floatColor, true);
   yOffset += (InpMainFontSize + 10);

   // 5. PROFIT DU JOUR RÉALISÉ
   if(InpShowDailyProfit)
   {
      string sign = (todayProfit > 0) ? "+" : "";
      string profitStr = StringFormat("%s %s%s%.2f", txtDaily, sign, currency, todayProfit);
      color profitColor = (todayProfit > 0) ? clrMediumSeaGreen : ((todayProfit < 0) ? clrCoral : clrSilver);
      SetLabel(objDailyProfit, profitStr, xOffset, yOffset, 9, profitColor, true);
      yOffset += 22;
   }
   else ObjectDelete(0, objDailyProfit);

   // 6. Statistiques de session (Score & Winrate)
   if(InpShowSessionStats)
   {
      int totalTrades = wins + losses;
      double winrate = (totalTrades > 0) ? ((double)wins / (double)totalTrades) * 100.0 : 0.0;
      string statsStr = StringFormat("%s %dW - %dL (%.0f%%)", txtScore, wins, losses, winrate);
      SetLabel(objStats, statsStr, xOffset, yOffset, 9, clrLightGray, false);
      yOffset += 20;
   }
   else ObjectDelete(0, objStats);

   // 7. Solde du compte (Masqué par défaut)
   if(InpShowBalance)
   {
      double balance = AccountInfoDouble(ACCOUNT_BALANCE);
      string balStr = StringFormat("%s %s%.2f", txtBalance, currency, balance);
      SetLabel(objBalance, balStr, xOffset, yOffset, 9, clrDimGray, false);
   }
   else ObjectDelete(0, objBalance);

   ChartRedraw();
}

//+------------------------------------------------------------------+
//| Event Timer                                                      |
//+------------------------------------------------------------------+
void OnTimer()
{
   UpdateDashboard();
}

//+------------------------------------------------------------------+
//| OnCalculate                                                      |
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
   return rates_total;
}
//+------------------------------------------------------------------+
