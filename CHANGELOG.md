# Changelog

## 1.00 — 2026-12-18
- Extraction du moteur commun de calcul `PolarityAlignmentEngine.mqh` (version `1.00`) dans `MQL5/Include/Paolo/`.
- Refactorisation de l'indicateur `Paolo_Polarity_Alignment.mq5` pour s'appuyer sur le moteur partagé (aucun changement de comportement, signaux, niveaux, stops et affichage 100% identiques).
- Ajout de l'option `InpDebugExport` permettant d'exporter les signaux d'entrée/sortie vers `MQL5/Files/PPA_signals.csv`.
- Nouvel EA `Paolo_Polarity_Alignment_EA.mq5` (version `1.00`) utilisant le moteur partagé, avec placement d'ordres stop, dimensionnement par risque fixe ou %, option de clôture au changement de polarité, sécurités (spread, max positions, perte journalière) et alertes.
- Documentation d'installation (`INSTALL.md`), guide complet de l'EA (`docs/Paolo_Polarity_Alignment_EA.md`) et mise à jour de `README.md`.
