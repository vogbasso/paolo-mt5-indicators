# Changelog

## Paolo Polarity + Alignment : regroupement des alertes par type et canaux
- Regroupement des réglages d'alertes dans une section unique avec interrupteurs individuels : `InpAlertMacro`, `InpAlertPolarity`, `InpAlertPOL1`, `InpAlertPOL2`, `InpAlertALI`, `InpAlertPerfect`, `InpAlertPerfectPB`.
- Sélection indépendante des canaux d'alerte : pop-up sonore PC (`InpAlertPopup`) et notification push mobile (`InpEnablePush`).
- Introduction de `SendPaoloAlert` pour centraliser l'envoi vers les canaux actifs.
- Rendu bilingue (FR/EN) des notifications d'entrées et sorties POL1, POL2 et ALI.
- Mise à jour de la documentation dans `docs/Paolo_Polarity_Alignment.md`.

## Paolo LiveStream Profit HUD 1.30 : ajout au dépôt, score par position, rafraîchissement par timer
- Ajout de l'indicateur `Paolo_LiveStream_ProfitHUD.mq5` au dépôt.
- Optimisation des performances : rafraîchissement pris en charge uniquement par le timer (1 seconde), `OnCalculate` allégé.
- Calcul du score (Wins/Losses) consolidé par position (`DEAL_POSITION_ID`) et non par deal de sortie unitaire.
- Ajout de la documentation complète bilingue (`docs/Paolo_LiveStream_ProfitHUD.md`) et référencement dans le `README.md`.

## 1.10 — 2026-12-18
- Ajout des alertes d'alignement parfait 80→81920 dans `Paolo_Polarity_Alignment.mq5` (`InpAlertPerfect` et `InpAlertPerfectPB`, indépendantes de `InpAlerts`).
- Suivi d'épisode d'alignement parfait complet avec détection de pullback 20/80 et alerte de breakout (avec rappel du stop MM320 et sortie 80 croise 1280).
- Affichage du statut d'alignement parfait dans la ligne d'état 1 de la sous-fenêtre (`ALIGNEMENT PARFAIT ACHAT/VENTE`).
- Documentation mise à jour dans `docs/Paolo_Polarity_Alignment.md`.

## 1.00 — 2026-12-18
- Extraction du moteur commun de calcul `PolarityAlignmentEngine.mqh` (version `1.00`) dans `MQL5/Include/Paolo/`.
- Refactorisation de l'indicateur `Paolo_Polarity_Alignment.mq5` pour s'appuyer sur le moteur partagé (aucun changement de comportement, signaux, niveaux, stops et affichage 100% identiques).
- Ajout de l'option `InpDebugExport` permettant d'exporter les signaux d'entrée/sortie vers `MQL5/Files/PPA_signals.csv`.
- Nouvel EA `Paolo_Polarity_Alignment_EA.mq5` (version `1.00`) utilisant le moteur partagé, avec placement d'ordres stop, dimensionnement par risque fixe ou %, option de clôture au changement de polarité, sécurités (spread, max positions, perte journalière) et alertes.
- Documentation d'installation (`INSTALL.md`), guide complet de l'EA (`docs/Paolo_Polarity_Alignment_EA.md`) et mise à jour de `README.md`.
