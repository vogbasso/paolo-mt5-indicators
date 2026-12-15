# ⚡ Paolo Polarity + Alignment System (MT5)

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

`Paolo_Polarity_Alignment` combines Paolo's quantitative trading methodologies into a **unified dual-execution display engine**:
1. **Macro Trend Lock**: Regulates trade permissions based on macro regimes (MA 5120 vs MA 81920) and unlock transitions (MA 1280 crossing MA 5120).
2. **3-MA Polarity System**: Differentiates `POL1-A`, `POL1-B`, and `POL2` execution engines.

> **⚠️ Pure Display Indicator**: This indicator calculates and displays virtual trading setups, levels, and execution tracking on your chart. **It never places any real orders** (no `OrderSend` / automated trading).

### 🔒 1. Macro Trend Lock
* **Macro Trend Direction**: Bullish (`MA5120 > MA81920`) or Bearish (`MA5120 < MA81920`).
* **Lock at Crossover**: Whenever MA 5120 crosses MA 81920, a new macro regime begins and **all signals are locked** (`macroUnlocked = false`).
* **Unlocking Condition**: Occurs at the first crossover of MA 1280 over MA 5120 in the macro trend direction that takes place **after** the macro crossover (MA 1280 crosses above MA 5120 for buy, below MA 5120 for sell).
* **Persistence**: Once unlocked, trading remains unlocked until the next MA 5120 / MA 81920 crossover.
* **History Requirement**: At least **82,000 M1 bars** must be available in MT5 chart history (*Tools > Options > Charts > Max bars in chart*). If history is insufficient, line 2 displays `"MACRO: not enough history (81920 bars required)"` and POL signals are blocked.
* **Filter Disabled Mode** (`InpFilterMode = FILTER_OFF` or outside M1 when `FILTER_AUTO`): signals in both directions are permitted without lock or cloud constraints. The Macro ribbon is drawn in dark gray with `"MACRO: filter off"` on status line 2.
* **Subwindow Ribbon Bands**:
  * **Polarity Ribbon (1.1 -> 1.5)**: Green (Bullish), Red (Bearish), Gray (Neutral).
  * **Alignment Ribbon (0.5 -> 0.9)**: Drawn by default (`InpShowAliRibbon = true`). Green (Strict Bull), Red (Strict Bear), Orange (Neutral / Exit). Signals and trading levels can be enabled independently (`InpShowAliSignals = false` by default).
  * **Macro Lock Ribbon (0.0 -> 0.4)**: Gray (Locked / Filter Off), Green (Unlocked Bullish), Red (Unlocked Bearish).
* **Unlock Marker**: Gold arrow in subwindow at level 0.45 (`InpShowUnlockMark`), paired with a dotted vertical chart line and "Unlock buy" / "Unlock sell" text.

### ☁️ 2. Hybrid Cloud Filter (MA 20480 / MA 81920)
* When MA 5120 is between MA 20480 and MA 81920, trades require that the close, MA 1280, and the slope of MA 5120 over 1280 bars all agree with the trade direction.

### 🌟 3. Polarity Engine (MA 320, 1280, 5120)
* **Cloud & Polarity**: Formed by MA 320, 1280, 5120 (`top` and `bot`).
  * Bullish (+1): `MA20 > top`. Bearish (-1): `MA20 < bot`.
  * Preserves polarity state between cloud boundaries.
* **Stop Loss**: Fixed at the previous polarity extreme (`prevExt`).
* **Exit**: Position closes at polarity reversal, marking the exit and result in R.

### 🎯 4. POL1-A vs POL1-B Execution
First entry of each new polarity cycle in the unlocked macro trend direction:
* **Trigger**: MA 5 / MA 20 pullback beyond the 3-MA cloud followed by a breakout of the frozen extreme level. Max 1 POL1 per polarity cycle.
* **POL1-A**: MA 1280 on the correct side of MA 5120 AND MA 5120 on the correct side of MA 81920:
  * Buy: `MA1280 > MA5120 > MA81920`.
  * Sell: `MA1280 < MA5120 < MA81920`.
* **POL1-B**: MA 1280 on the wrong side of MA 5120 but correct side of MA 81920:
  * Buy: `MA5120 > MA1280 > MA81920`.
  * Sell: `MA5120 < MA1280 < MA81920`.
* **Disallowed**: No POL1 if MA 1280 is on the wrong side of MA 81920.

### 💎 5. Updated POL2 Rules
Max 1 POL2 per polarity cycle, requiring an open macro lock in the macro trend direction:
* **Initial Strict Alignment**: `MA80 > MA320 > MA1280 > MA5120` (buy) or `MA80 < MA320 < MA1280 < MA5120` (sell).
* **Deep Pullback**: `MA80` **alone** crosses back beyond MA 1280:
  * Buy: `MA80 < MA1280` (no condition on MA320).
  * Sell: `MA80 > MA1280` (no condition on MA320).
* **Realignment**: Strict alignment regained (`MA80 > 320 > 1280 > 5120` for buy; inverse for sell).
* **Trigger**: MA 5 beyond MA 20 records extreme; as soon as MA 5 crosses MA 20, that level is frozen; entry on breakout.
* **Stop Loss**: Midpoint `(MA1280 + MA5120) / 2` at entry (minimum 0.15% distance).

---

## 🇫🇷 Français

`Paolo_Polarity_Alignment` réunit les méthodologies de trading quantitatif de Paolo au sein d'un **moteur d'affichage combiné** :
1. **Verrou de Tendance Longue** : Régule l'autorisation des signaux selon le régime macro (MM5120 vs MM81920) et le déverrouillage (MM1280 croisant la MM5120).
2. **Système de Polarité 3 Moyennes** : Moteur d'exécution séparant `POL1-A`, `POL1-B` et `POL2`.

> **⚠️ Indicateur d'Affichage Pur** : Cet indicateur calcule et affiche les configurations, niveaux et résultats de trades virtuels sur votre graphique. **Il ne passe aucun ordre sur le marché** (aucun `OrderSend` / pas de trading automatique).

### 🔒 1. Verrou de Tendance Longue
* **Sens de la Tendance Longue** : Acheteuse (`MM5120 > MM81920`) ou Vendeuse (`MM5120 < MM81920`).
* **Verrouillage au Croisement** : À chaque croisement MM5120 / MM81920, la tendance longue commence et **tous les signaux sont verrouillés** (`macroUnlocked = false`).
* **Condition de Déverrouillage** : Au premier croisement de la MM1280 sur la MM5120 dans le sens de la tendance longue survenu **après** le croisement MM5120/MM81920 (MM1280 croise au-dessus de MM5120 pour l'achat, sous MM5120 pour la vente).
* **Persistance** : Une fois déverrouillé, tout reste permis jusqu'au prochain croisement MM5120 / MM81920 (nouveau verrou).
* **Exigence d'historique** : Au moins **82 000 bougies M1** doivent être chargées (*Outils > Options > Graphiques > Barres max*). Si l'historique est insuffisant, la ligne 2 affiche `"MACRO: historique insuffisant (81920 bougies requises)"` et les signaux POL sont bloqués.
* **Filtre désactivé** (`InpFilterMode = FILTER_OFF` ou hors M1 en `FILTER_AUTO`) : les signaux sont permis dans les deux sens sans contrainte de verrou ni de cloud. Le ruban macro s'affiche en gris foncé avec la mention `"MACRO: filtre désactivé"` en ligne 2.
* **Trois Bandes de Ruban en sous-fenêtre** :
  * **Ruban Polarité (1.1 à 1.5)** : Vert (Acheteur), Rouge (Vendeur), Gris (Neutre).
  * **Ruban Alignement (0.5 à 0.9)** : Affiché par défaut (`InpShowAliRibbon = true`). Vert (Strict Achat), Rouge (Strict Vente), Orange (Neutre / Sortie). Les signaux et niveaux de trade sont activables séparément (`InpShowAliSignals = false` par défaut).
  * **Ruban Verrou Macro (0.0 à 0.4)** : Gris (Verrouillé / Filtre off), Vert (Déverrouillé Achat), Rouge (Déverrouillé Vente).
* **Marqueur de déverrouillage** : Flèche dorée dans la sous-fenêtre à 0.45 (`InpShowUnlockMark`), accompagnée d'une ligne verticale pointillée sur le graphique avec le libellé « Déverrouillage achat » ou « Déverrouillage vente ».

### ☁️ 2. Règle du Cloud Hybride (MM 20480 / MM 81920)
* Si la MM5120 se trouve entre la MM20480 et la MM81920, un signal n'est valide que si le cours (clôture), la MM1280 et la pente de la MM5120 sur 1280 bougies sont tous alignés dans le sens du trade.

### 🌟 3. Polarité 3 Moyennes (MM 320, 1280, 5120)
* **Nuage de Fond** : `top = max(MM320, 1280, 5120)` et `bot = min(MM320, 1280, 5120)`.
  * Acheteuse (+1) : `MM20 > top`. Vendeuse (-1) : `MM20 < bot`.
  * Maintien de l'état précédent entre les bornes.
* **Stop Loss** : Extrême de la polarité précédente (`prevExt`).
* **Sortie** : À l'inversion de polarité, marquant la sortie avec le résultat en R.

### 🎯 4. Distinction POL1-A et POL1-B
Première entrée de chaque nouvelle polarité dans le sens de la tendance longue déverrouillée :
* **Déclencheur** : Pullback MM5 / MM20 au-delà du nuage des 3 MM puis cassure du plus haut/bas figé. Maximum 1 POL1 par cycle de polarité.
* **POL1-A** : MM1280 du bon côté de MM5120 ET MM5120 du bon côté de MM81920 :
  * Achat : `MM1280 > MM5120 > MM81920`.
  * Vente : `MM1280 < MM5120 < MM81920`.
* **POL1-B** : MM1280 du mauvais côté de MM5120 mais du bon côté de MM81920 :
  * Achat : `MM5120 > MM1280 > MM81920`.
  * Vente : `MM5120 < MM1280 < MM81920`.
* **Interdiction** : Aucun POL1 si la MM1280 est du mauvais côté de la MM81920.

### 💎 5. Nouvelles Règles Validées de POL2
Un seul POL2 par cycle de polarité, verrou ouvert et dans le sens de la tendance longue :
* **Alignement Strict Initial** : `MM80 > MM320 > MM1280 > MM5120` (achat) ou inverse (vente).
* **Pullback Profond** : La **MM80 SEULE** repasse sous la MM1280 :
  * Achat : `MM80 < MM1280` (sans condition sur la MM320).
  * Vente : `MM80 > MM1280` (sans condition sur la MM320).
* **Réalignement** : Réalignement strict (`MM80 > 320 > 1280 > 5120` à l'achat, inverse à la vente).
* **Déclencheur** : MM5 au-dessus de MM20 note le plus haut ; dès que MM5 passe sous MM20, ce niveau est figé ; signal à la cassure.
* **Stop Loss** : Milieu `(MM1280 + MM5120) / 2` lors du signal (distance minimum 0.15 %).

---

## 👤 Author & Copyright

* **Author & Lead Developer**: **Vogel Sessien Paolo BASSO**
* **MQL5 Community Profile**: [vogelpaolo](https://www.mql5.com/en/users/vogelpaolo)
* **GitHub Profile**: [@vogbasso](https://github.com/vogbasso)
* **Official Repository**: [paolo-mt5-indicators](https://github.com/vogbasso/paolo-mt5-indicators)
* **Legal Copyright**: © 2026 Vogel Sessien Paolo BASSO — MIT License


---
📈 Backtest : [résultats historiques / historical results](backtests/Backtest_Paolo_Polarity_Alignment.md)
