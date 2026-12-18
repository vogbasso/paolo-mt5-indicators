# 📺 Paolo LiveStream Profit HUD

[🇫🇷 Français](#-français) | [🇬🇧 English](#-english)

---

## 🇫🇷 Français

### À quoi sert l'indicateur ?

**Paolo LiveStream Profit HUD** est un widget graphique discret et élégant conçu pour les sessions de trading en direct (YouTube, Twitch, Discord, TikTok). Il affiche en temps réel les informations clés du compte sans encombrer le graphique :

- **Paire et Timeframe** (ex: `XAUUSD • M1` en doré).
- **P&L Flottant en grand** : gain ou perte non réalisé(e) en cours sur le compte, mis à jour chaque seconde avec code couleur dynamique (vert si positif, rouge si négatif).
- **Profit Réalisé du Jour** : cumul net des gains et pertes encaissés depuis 00:00 (heure serveur du broker).
- **Score de Session** : nombre de positions gagnantes et perdantes de la journée (`Wins - Losses`) ainsi que le taux de réussite (`Winrate %`).
- **Solde Total (Optionnel)** : masqué par défaut pour préserver la confidentialité du capital lors des diffusions en direct.

### Paramètres d'Entrée

| Groupe | Paramètre | Type | Valeur par défaut | Description |
| :--- | :--- | :---: | :---: | :--- |
| **0. Langue du Live Stream** | `InpLanguage` | `ENUM_HUD_LANG` | `LANG_BILINGUAL` | Langue du widget : `LANG_BILINGUAL` (FR / EN), `LANG_EN` (anglais) ou `LANG_FR` (français). |
| **1. Position & Style** | `InpCorner` | `ENUM_BASE_CORNER` | `CORNER_LEFT_UPPER` | Coin d'ancrage du widget sur le graphique (haut-gauche par défaut). |
| | `InpXDistance` | `int` | `20` | Marge horizontale par rapport au coin (en pixels). |
| | `InpYDistance` | `int` | `25` | Marge verticale par rapport au coin (en pixels). |
| | `InpMainFontSize` | `int` | `18` | Taille de la police du P&L flottant en direct (16 à 22 recommandé). |
| | `InpCardBgColor` | `color` | `C'14,14,18'` | Couleur de fond du widget (thème sombre discret). |
| | `InpCardBorderColor` | `color` | `C'40,40,50'` | Couleur de la bordure du widget. |
| **2. Options Live Stream** | `InpShowSymbol` | `bool` | `true` | Afficher la ligne paire & timeframe en doré. |
| | `InpShowDailyProfit` | `bool` | `true` | Afficher le profit net déjà clôturé aujourd'hui. |
| | `InpShowSessionStats` | `bool` | `true` | Afficher le score (Wins/Losses) et le winrate. |
| | `InpShowBalance` | `bool` | `false` | Afficher le solde total du compte (masqué par défaut pour le stream). |

### Notes Techniques

- **Rafraîchissement** : L'affichage est actualisé chaque seconde via un timer système (`EventSetTimer(1)`). L'appel `OnCalculate` est allégé au maximum pour éviter toute surcharge processeur lors des flux de ticks rapides.
- **Début de journée** : Le "jour" (profit journalier, score de positions) démarre à minuit (`00:00:00`) heure du serveur de votre broker (non pas l'heure locale de votre ordinateur).
- **Portée globale du compte** : Le P&L flottant, le profit réalisé et le score calculés concernent l'intégralité du compte de trading (tous symboles confondus), et pas uniquement l'actif affiché sur le graphique.
- **Score par position** : Les sorties partielles sur une même position sont consolidées par identifiant de position (`DEAL_POSITION_ID`) afin qu'une position clôturée en plusieurs fois ne compte qu'une seule fois dans le score.

---

## 🇬🇧 English

### Purpose of the Indicator

**Paolo LiveStream Profit HUD** is a sleek, professional on-chart widget designed for live trading sessions (YouTube, Twitch, Discord, TikTok). It displays essential account metrics in real time without cluttering your analysis:

- **Symbol & Timeframe** (e.g. `XAUUSD • M1` in gold).
- **Large Floating P&L**: real-time unrealized profit/loss across the account, updated every second with dynamic coloring (green for profit, red for loss).
- **Closed Daily Profit**: net realized P&L since 00:00 (broker server time).
- **Session Score**: count of closed winning vs losing positions (`Wins - Losses`) along with winrate percentage (`%`).
- **Account Balance (Optional)** : hidden by default to protect capital privacy during public livestreams.

### Input Parameters

| Group | Parameter | Type | Default Value | Description |
| :--- | :--- | :---: | :---: | :--- |
| **0. Live Stream Language** | `InpLanguage` | `ENUM_HUD_LANG` | `LANG_BILINGUAL` | Widget language: `LANG_BILINGUAL` (FR / EN), `LANG_EN` (English) or `LANG_FR` (French). |
| **1. Position & Style** | `InpCorner` | `ENUM_BASE_CORNER` | `CORNER_LEFT_UPPER` | Widget anchor corner on the chart (default: upper left). |
| | `InpXDistance` | `int` | `20` | Horizontal margin from corner (pixels). |
| | `InpYDistance` | `int` | `25` | Vertical margin from corner (pixels). |
| | `InpMainFontSize` | `int` | `18` | Font size for live floating P&L (recommended: 16 to 22). |
| | `InpCardBgColor` | `color` | `C'14,14,18'` | Background color (clean dark theme). |
| | `InpCardBorderColor` | `color` | `C'40,40,50'` | Border outline color. |
| **2. Stream Options** | `InpShowSymbol` | `bool` | `true` | Show symbol & timeframe header in gold. |
| | `InpShowDailyProfit` | `bool` | `true` | Show net profit realized today. |
| | `InpShowSessionStats` | `bool` | `true` | Show session score (Wins/Losses) and winrate. |
| | `InpShowBalance` | `bool` | `false` | Show total account balance (hidden by default for streaming). |

### Technical Notes

- **Refresh Rate**: Updates every second using a native system timer (`EventSetTimer(1)`). `OnCalculate` is kept minimal to eliminate CPU overhead during heavy tick activity.
- **Day Boundary**: The day (daily profit and closed position score) resets at midnight (`00:00:00`) broker server time (not local PC time).
- **Account-Wide Scope**: Floating P&L, closed daily profit, and win/loss scores monitor the entire trading account across all open/closed instruments, not just the chart symbol.
- **Position-Level Score**: Partial exits are consolidated by position ticket (`DEAL_POSITION_ID`), guaranteeing that a single position closed in multiple executions counts as exactly one win or loss.
