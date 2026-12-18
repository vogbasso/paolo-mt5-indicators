# ⚡ Paolo MT5 Quantitative Indicators Suite

![Platform](https://img.shields.io/badge/Platform-MetaTrader%205-blue.svg)
![Language](https://img.shields.io/badge/Language-MQL5-orange.svg)
![License](https://img.shields.io/badge/License-MIT-purple.svg)
![Author](https://img.shields.io/badge/Author-Vogel%20Sessien%20Paolo%20BASSO-gold.svg)

A professional suite of quantitative trading indicators for MetaTrader 5 (MT5), engineered for institutional momentum detection, multi-timeframe cloud polarity, and algorithmic execution.

---

### 🌐 Language / Langue : [🇬🇧 English](#-flagship-indicator-paolo-polarity--alignment) | [🇫🇷 Français](#-indicateur-phare--paolo-polarity--alignment)

## ⭐ Flagship Indicator: Paolo Polarity + Alignment

The most complete and best-performing system of the suite: one indicator that tells you **whether to trade, in which direction, where to enter, where to place the stop and when to exit**.

- 🔒 **Macro trend lock**: trades only in the long-trend direction (MA5120 vs MA81920), unlocked at the first MA1280 / MA5120 crossover — filters out false trend changes.
- 🌟 **3-MA polarity** (MA20 vs MA320 / MA1280 / MA5120) with three signal types: **POL1-A** (trend resumption), **POL1-B** (return after a deep pullback), **POL2** (confirmation after strict realignment).
- 📏 **Alignment ribbon** (MA80 / MA320 / MA1280 / MA5120) for observation.
- 💼 **Investor mode**: buys only, one setting.
- 🖥️ Display only: entry levels, stops, exits and results in R — never places orders.

| Gold M1, 2010 → 2026 (50 $ risk per position) | Profit | Max drawdown | Losing years |
|---|---|---|---|
| Both directions | +19,383 $ | 1,389 $ | **1 / 17** |
| Investor mode (buys only) | +11,499 $ | 914 $ | 2 / 17 |

👉 [Read the guide](docs/Paolo_Polarity_Alignment.md) · [Full backtest](docs/backtests/Backtest_Paolo_Polarity_Alignment.md)

> Simulated historical results. Past performance does not guarantee future results.

## ⭐ Indicateur phare : Paolo Polarity + Alignment

Le système le plus complet et le plus performant de la suite : un seul indicateur qui vous dit **s'il faut trader, dans quel sens, où entrer, où placer le stop et quand sortir**.

- 🔒 **Verrou de tendance longue** : ne trade que dans le sens de la tendance longue (MM5120 contre MM81920), déverrouillé au premier croisement MM1280 / MM5120 — écarte les faux changements de tendance.
- 🌟 **Polarité 3 moyennes** (MM20 contre MM320 / MM1280 / MM5120) avec trois types de signaux : **POL1-A** (reprise de la tendance), **POL1-B** (retour après un pullback profond), **POL2** (confirmation après le réalignement strict).
- 📏 **Ruban d'alignement** (MM80 / MM320 / MM1280 / MM5120) en observation.
- 💼 **Mode investisseur** : achats seulement, en un seul réglage.
- 🖥️ Affichage uniquement : niveaux d'entrée, stops, sorties et résultats en R — aucun ordre passé.

| Or M1, 2010 → 2026 (risque de 50 $ par position) | Gain | Baisse max | Années perdantes |
|---|---|---|---|
| Les deux sens | +19 383 $ | 1 389 $ | **1 / 17** |
| Mode investisseur (achats seulement) | +11 499 $ | 914 $ | 2 / 17 |

👉 [Lire le guide](docs/Paolo_Polarity_Alignment.md#-français) · [Backtest complet](docs/backtests/Backtest_Paolo_Polarity_Alignment.md#-français)

> Résultats historiques simulés. Les performances passées ne préjugent pas des performances futures.

---

## 📊 Indicators Hub

| Indicator | Role & Strategy | Documentation | Status |
| :--- | :--- | :---: | :---: |
| **Paolo Polarity + Alignment** | Trend system: macro trend lock (MA5120 / MA81920 + first MA1280 / MA5120 crossover), 3-MA polarity with POL1-A, POL1-B and POL2 signals, alignment ribbon for observation, investor mode (buys only). | [Read Docs](docs/Paolo_Polarity_Alignment.md) · [Backtest](docs/backtests/Backtest_Paolo_Polarity_Alignment.md) | ⭐ Flagship |
| **Paolo Custom RSI** | Relative Strength Index with dynamic cloud fills, real-time trading hours RVOL telemetry, and full-cycle breakout signals. | [Read Docs](docs/Paolo_Custom_RSI.md) · [Backtest](docs/backtests/Backtest_Paolo_Custom_RSI.md) | [MQL5 CodeBase Pending](https://www.mql5.com/en/users/vogelpaolo) |
| **Paolo Polarity Double** | Trend following & breakout engine on 2 long-term MAs (1280 / 5120 Cloud). Tracks polarity extremes, dynamic stop losses, and execution pullbacks. | [Read Docs](docs/Paolo_Polarity_Double.md) · [Backtest](docs/backtests/Backtest_Paolo_Polarity_Double.md) | Quantitative Core |
| **Paolo Polarity Triple** | 3-MA Polarity suite (320 intermediate filter + 1280 / 5120 Cloud). Multi-horizon momentum with strict pullback entries. | [Read Docs](docs/Paolo_Polarity_Triple.md) · [Backtest](docs/backtests/Backtest_Paolo_Polarity_Triple.md) | Quantitative Core |
| **Paolo MA Alignment** | Complete 4-MA execution system: strict-with-hold ribbon, realignment markers, virtual trade engine (5/20 pullback, midpoint SL, R-multiple exit). | [Read Docs](docs/Paolo_MA_Alignment.md) · [Backtest](docs/backtests/Backtest_Paolo_MA_Alignment.md) | Quantitative Core |
| **Paolo BBW Compression** | Bollinger Band Width (%) on a long period with a lookback compression floor to spot extreme volatility squeezes. | [Read Docs](docs/Paolo_BBW_Compression.md) · [Study](docs/backtests/Backtest_Paolo_BBW_Compression.md) | Quantitative Core |
| **Paolo RVOL Curve** | Relative volume curve (tick volume / 21-bar average) with progression / exhaustion colors and live HUD. | [Read Docs](docs/Paolo_RVOL_Curve.md) · [Study](docs/backtests/Backtest_Paolo_RVOL_Curve.md) | Quantitative Core |
| **Paolo Cloud Traversal** | Binary trend ribbon (MA20 vs 1280 / 5120 cloud) with one trade per trend, far-cloud stop, TP1 1:1, TP2 1:3 and final exit on cloud re-crossing. | [Read Docs](docs/Paolo_Cloud_Traversal.md) · [Backtest](docs/backtests/Backtest_Paolo_Cloud_Traversal.md) | Quantitative Core |
| **Paolo LiveStream Profit HUD** | Clean streaming overlay HUD displaying live floating P&L, daily realized profit, win/loss score and winrate with balance privacy. | [Read Docs](docs/Paolo_LiveStream_ProfitHUD.md) | Quantitative Core |


## 🤖 Expert Advisors (EAs)

| Expert Advisor | Role & Execution Engine | Documentation |
| :--- | :--- | :---: |
| **Paolo Polarity + Alignment EA** | Automated execution of the flagship system: stop pending orders, dynamic risk/lot sizing, optional polarity exits, daily loss safeguards, shared calculation engine (`PolarityAlignmentEngine.mqh`). | [Read Docs](docs/Paolo_Polarity_Alignment_EA.md) |

---

## 📈 Backtests

Historical backtests of the trading systems (methodology, data, limitations and results): [docs/backtests](docs/backtests/README.md). Past performance does not guarantee future results.

---

## 📥 Quick Installation (3 Steps)

1. **Copy Indicators**: Open MetaTrader 5, click **File** > **Open Data Folder** (`Fichier` > `Ouvrir le dossier des données`), and copy all `.mq5` files from `MQL5/Indicators/` into your terminal's `MQL5/Indicators/` folder.
2. **Compile**: Open MetaEditor (**F4**), open each indicator and press **F7** (`Compile`).
3. **Attach to Chart**: In MT5, open the Navigator panel (**Ctrl+N**), right-click **Indicators** > **Refresh**, then drag any indicator onto your chart.

---

## 👤 Author & Copyright

* **Author & Lead Developer**: **Vogel Sessien Paolo BASSO**
* **MQL5 Community Profile**: [vogelpaolo](https://www.mql5.com/en/users/vogelpaolo)
* **GitHub Profile**: [@vogbasso](https://github.com/vogbasso)
* **Official Repository**: [paolo-mt5-indicators](https://github.com/vogbasso/paolo-mt5-indicators)
* **Legal Copyright**: © 2026 Vogel Sessien Paolo BASSO — MIT License

---

## 📄 License

This repository is licensed under the [MIT License](LICENSE) - free for private and commercial algorithmic trading.
