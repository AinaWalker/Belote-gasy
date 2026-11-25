# Sécurité

## Signaler une faille

Ne pas ouvrir d'issue publique. Utiliser l'onglet **Security → Report a vulnerability**
du dépôt (signalement privé), ou contacter directement le mainteneur.

## État actuel de l'application

- L'application est **entièrement hors ligne** : aucun appel réseau, aucun compte,
  aucune donnée personnelle collectée.
- Le build de production ne demande **aucune permission Android** (pas même Internet).
  La permission Internet n'existe que dans les builds de debug et profile, pour les outils
  de développement Flutter.

## Règles du projet

### Secrets (clés, mots de passe, tokens)

- **Aucun secret dans le code ni dans Git**, y compris dans l'historique.
  Le `.gitignore` exclut `.env`, `*.jks`, `*.keystore`, `key.properties`, `*.pem`, etc.
- Les secrets nécessaires à la CI (clé de signature Android, clés d'API futures) vont dans
  **Settings → Secrets and variables → Actions** du dépôt, et sont lus par les workflows via
  `${{ secrets.NOM }}`. Ils ne sont jamais affichés dans les logs.
- Un fichier `.env.example` (sans valeur réelle) peut documenter les variables attendues.
- Si un secret est commité par erreur : le **révoquer et le régénérer immédiatement**.
  Le supprimer de Git ne suffit pas, il reste dans l'historique.

### Signature Android

- Les APK actuels sont signés avec la **clé de débogage** : réservés aux tests.
- Pour le Play Store : créer une clé d'upload dédiée, la conserver hors du dépôt
  (sauvegarde sûre), et la fournir à la CI par des secrets GitHub
  (keystore encodé en base64 + mots de passe).

### Intégration continue

- Chaque workflow déclare `permissions: contents: read` (droits minimaux).
- Les actions externes sont **épinglées par empreinte SHA** (avec la version en commentaire),
  pour qu'une étiquette modifiée en amont ne puisse pas injecter de code.
- **Dependabot** propose chaque semaine, en PR vers `staging`, les mises à jour des actions
  et des paquets Dart.

### Branches

- `main` et `staging` ne reçoivent que des PR relues par le mainteneur.
  À activer côté GitHub : **Settings → Rules → Rulesets** (PR obligatoire, pas de force push,
  pas de suppression).

## À prévoir pour le multijoueur en ligne

- Le serveur fait foi : il distribue, valide chaque coup avec le moteur et n'envoie
  à chaque joueur **que ses propres cartes**.
- Authentification des joueurs, limitation du débit, communications chiffrées (TLS).
- Anti-triche sur la coupe (le site de référence décale chaque coupe d'une carte au hasard).
- Tirages aléatoires côté serveur avec un générateur cryptographique (`Random.secure()`).
