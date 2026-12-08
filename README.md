# StreamBox IPTV

Lecteur IPTV Flutter pour Android, Android TV et Google TV, avec Xtream Codes, playlists M3U/M3U8, favoris, reprise, recherche et lecture HLS/TS/MP4/MKV via media_kit.

## Installation

```bash
flutter create .
# Remplacer pubspec.yaml, lib/ et android/app/src/main/AndroidManifest.xml par les fichiers de ce dossier
flutter pub get
flutter run
```

Pour compiler Android TV :

```bash
flutter build apk --release
```

## Ajouter Xtream Codes

La couche `XtreamService` est prête pour `player_api.php`. Ajoutez une interface de formulaire qui construit un `PlaylistProfile` avec `PlaylistKind.xtream`, `serverUrl`, `username` et `password`, puis appelez `AppState.addXtream(profile)`.

## Points de production

- Ne journalisez jamais les mots de passe et utilisez un stockage chiffré si les exigences de conformité l’imposent.
- Ajoutez les tests unitaires du parseur M3U et les tests d’intégration Xtream avec des fixtures hors ligne.
- Le manifeste autorise le HTTP clair pour les fournisseurs legacy ; désactivez `usesCleartextTraffic` si tous les serveurs utilisent HTTPS.
- Les commandes D-Pad sont couvertes par `FocusableActionDetector`; les cartes ont un contour et un léger zoom lorsqu’elles reçoivent le focus.
