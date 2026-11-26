# Plan — Multijoueur

> Statut : **proposition**, à relire et à corriger.
> Décision d'architecture : [ADR 0002](../adr/0002-multijoueur-serveur-autoritaire.md) (serveur autoritaire en Dart).
> Méthode inchangée : **SDD + TDD**. Chaque étape commence par une spec, puis des tests rouges, puis le code.

## 1. Objectif

Jouer au Giretra **à plusieurs, chacun sur son téléphone** :

- entre amis, dans une **salle privée** rejointe avec un code ou un lien (WhatsApp, Messenger…) ;
- les **places vides sont prises par des robots** : on peut jouer à 2 contre 2 robots, à 3, ou à 4 humains ;
- une partie doit **survivre aux coupures de réseau** : on revient dans la partie, et un robot joue à notre place en
  attendant.

Le mode solo contre les robots reste disponible **hors ligne**.

## 2. Architecture cible

```
┌────────────┐   wss:// (JSON)   ┌──────────────────────────────┐
│ App Flutter│ ◄───────────────► │ Serveur Dart (server/)       │
│  - Session │                   │  - salles, places, minuteurs │
│    locale  │                   │  - giretra_engine (règles)   │
│  - Session │                   │  - journal d'événements      │
│    distante│                   └──────────────┬───────────────┘
└────────────┘                                  │
                                         Base de données
                                  (comptes, parties, journaux)
```

Organisation du dépôt :

| Dossier | Rôle | Nouveau ? |
|---|---|---|
| `packages/engine` | Règles (inchangées) + sérialisation + vue par joueur | modifié |
| `packages/protocol` | Messages client ↔ serveur, partagés par l'app et le serveur | nouveau |
| `server/` | Serveur Dart (`shelf` + WebSocket), salles, minuteurs, persistance | nouveau |
| `app/` | Écrans de salle, session distante, reconnexion | modifié |

### Principes

1. **Le serveur décide de tout.** Le téléphone envoie des intentions (« je joue ♥V »), le serveur vérifie avec le
   moteur, puis diffuse le résultat. Un coup refusé ne change rien.
2. **Chacun ne voit que sa vue.** Le serveur n'envoie jamais la main d'un autre joueur, ni l'ordre du paquet.
3. **Journal d'événements.** Une partie est la suite de ses événements (donne, coupe, annonce, carte…). L'état se
   recalcule en rejouant le journal. Ça sert pour :
   - la reconnexion ;
   - la vérification après coup (anti-triche, litiges) ;
   - les rediffusions plus tard.
4. **Même écran, deux sessions.** L'interface parle à une interface `GameSession` :
   - `LocalSession` : les robots, comme aujourd'hui ;
   - `RemoteSession` : le serveur.

   Le code de la table ne change presque pas.
5. **Réseau faible d'abord.**
   - Les messages sont petits (quelques centaines d'octets).
   - Si le réseau coupe, le téléphone se reconnecte tout seul, en attendant un peu plus longtemps à chaque nouvel
     essai.
   - Pendant la coupure, un indicateur « hors ligne » s'affiche.

## 3. Étapes

Chaque étape est une ou plusieurs PR vers `staging`, testée et livrable.

### Étape 0 — Specs (aucun code)

- [ ] **`specs/multiplayer.md`** : salles, places, prêt / pas prêt, robots de remplacement, minuteur de tour,
  abandon, reconnexion, fin de partie. Règles numérotées `R-MP-…` et exemples `EX-MP-…`.
- [ ] **`specs/protocol.md`** : liste des messages, champs, versions, codes d'erreur.
- [ ] Questions ouvertes (§ 7) tranchées.

### Étape 1 — Moteur prêt pour le réseau

- [ ] Sérialisation JSON de l'état complet (paquet, négociation, plis, score de partie). Test : un aller-retour JSON
  redonne exactement le même état.
- [ ] `PlayerView` : ce qu'un joueur a le droit de voir. Test : la vue ne contient jamais les cartes des autres.
- [ ] Actions sous forme de commandes (`Cut`, `Bid`, `PlayCard`) appliquées par une seule fonction
  `apply(state, seat, action)`.
- [ ] Journal d'événements, avec un test qui rejoue une partie complète et retrouve le même état.
- [ ] Mélange avec un tirage aléatoire côté serveur, enregistré dans le journal pour pouvoir vérifier une partie.

### Étape 2 — Coupe interactive

- [ ] Écran de coupe : choisir de 6 à 26 cartes, par le dessus ou par le dessous (R-DEAL-02, R-DEAL-03).
- [ ] En solo : l'humain coupe quand c'est son tour, les robots coupent au hasard.
- [ ] Utile en solo dès maintenant, indispensable en multijoueur.

### Étape 3 — Serveur minimal (salle privée, sans compte)

- [ ] `packages/protocol` : messages typés, avec un numéro de version.
- [ ] `server/` : `shelf` + WebSocket, salles en mémoire.
- [ ] Créer une salle → **code de 6 caractères** difficile à deviner, et lien de partage.
- [ ] Rejoindre, choisir sa place et son équipe, « prêt ». Le créateur lance la partie ; les places vides deviennent
  des robots.
- [ ] Le serveur fait jouer les robots (même code que dans l'app).
- [ ] Identité provisoire : un pseudo et un identifiant d'appareil, sans compte.
- [ ] **Tests** :
  - 4 clients simulés jouent des centaines de parties complètes contre le serveur ;
  - aucun état incohérent ;
  - aucun coup illégal accepté.

### Étape 4 — App : jouer en ligne

- [ ] `GameSession` : extraire l'interface depuis `TableController`. `LocalSession` garde le comportement actuel.
- [ ] `RemoteSession` : connexion WebSocket, envoi des actions, affichage des vues reçues.
- [ ] Écrans : « Jouer en ligne » → créer une salle ou rejoindre avec un code ; salle d'attente avec les 4 places.
- [ ] Partage du lien d'invitation, qui ouvre l'app directement dans la salle.
- [ ] Textes fr / mg.

### Étape 5 — Coupures et lenteurs

- [ ] Reconnexion automatique : le serveur renvoie la vue complète, puis les événements manqués.
- [ ] **Minuteur de tour** (par exemple 30 s, réglable par le créateur). À la fin, un robot joue le coup.
- [ ] Joueur absent plus de N minutes : un robot le remplace jusqu'à son retour.
- [ ] Indicateurs : qui est connecté, qui réfléchit, temps restant.
- [ ] **Tests** : coupures simulées en plein pli, téléphone qui revient au mauvais moment, messages en double.

### Étape 6 — Mise en ligne du serveur

- [ ] Image Docker du serveur. Déploiement automatique sur un serveur de **staging** à chaque fusion dans `staging`,
  et sur la **prod** à chaque fusion dans `main`.
- [ ] Hébergement proche de Madagascar pour limiter la latence (Afrique du Sud ou Europe), à comparer : petit VPS,
  Fly.io, Cloud Run.
- [ ] Persistance (PostgreSQL ou SQLite au début) : parties en cours, journaux.
- [ ] Surveillance : journaux, disponibilité, nombre de parties.
- [ ] Secrets (clés, mots de passe de base) dans les secrets GitHub et chez l'hébergeur, **jamais dans le dépôt**
  (cf. `SECURITY.md`).

### Étape 7 — Comptes et statistiques (après une première version en ligne)

- [ ] Compte facultatif (Google, ou numéro de téléphone) pour retrouver son pseudo et ses stats sur un autre téléphone.
- [ ] Statistiques : parties jouées, victoires, capots.
- [ ] Liste d'amis et invitations par notification (FCM).

### Étape 8 — Plus tard

- Partie rapide avec des inconnus (file d'attente) et classement.
- Messages rapides prédéfinis et emojis, en fr / mg. Pas de discussion libre au début : il faudrait la modérer.
- Rediffusion d'une partie, tournois.
- Spectateurs.

## 4. Protocole (esquisse)

Client → serveur :

| Message | Contenu |
|---|---|
| `hello` | version du protocole, identifiant d'appareil, pseudo, jeton de reconnexion |
| `createRoom` | options (minuteur, difficulté des robots) |
| `joinRoom` | code |
| `takeSeat` / `ready` | place choisie |
| `action` | `cut` / `bid` / `play`, avec un **numéro de séquence** (une action renvoyée deux fois n'est comptée qu'une fois) |
| `ping` | présence |

Serveur → client :

| Message | Contenu |
|---|---|
| `room` | état de la salle (places, pseudos, prêts) |
| `view` | vue complète du joueur (à la connexion ou à la reconnexion) |
| `event` | un événement de jeu, numéroté |
| `error` | code + message (coup refusé, salle pleine, version trop ancienne…) |

## 5. Sécurité

- Serveur autoritaire : le téléphone ne peut ni tricher sur les règles, ni voir les autres mains.
- `wss://` uniquement (TLS).
- Codes de salle non devinables, limite de tentatives, limite de messages par seconde.
- Jetons de session signés et courts. Aucun secret dans l'app ni dans le dépôt.
- Données personnelles au minimum : un pseudo, pas de discussion libre.
- Signaler / bloquer un joueur (à partir de l'étape 7).

## 6. Tests

| Niveau | Quoi |
|---|---|
| Moteur | Aller-retour JSON, vues sans fuite, rejouer un journal = même état |
| Protocole | Chaque message s'encode et se décode à l'identique ; une version incompatible est refusée proprement |
| Serveur | 4 clients simulés × des centaines de parties ; coups illégaux refusés ; minuteurs ; reconnexions |
| App | `RemoteSession` contre un faux serveur ; écrans de salle ; indicateur hors ligne |
| Charge | N salles en parallèle sur le serveur de staging avant la prod |

## 7. Questions ouvertes (à trancher avant l'étape 0)

1. **Public visé d'abord** : seulement entre amis (salles privées), ou aussi avec des inconnus ?
2. **Comptes** : jouer sans compte (pseudo seul) pour commencer, ça vous va ?
3. **Minuteur de tour** : quelle durée ? Que se passe-t-il à la fin : un robot joue, ou la carte la plus faible ?
4. **Équipes** : le créateur place les joueurs, ou chacun choisit sa place ?
5. **Budget d'hébergement** : quelques euros par mois pour commencer, ça vous va ?
6. **Partie en Wi-Fi local sans internet** (même pièce) : utile pour vous, ou pas prioritaire ?
7. **Coupe** : chaque humain coupe lui-même quand c'est son tour (comme à la vraie table) ?

## 8. Ordre conseillé

`Étape 0 → 1 → 2 → 3 → 4 → 5 → 6`. Ces étapes donnent une **première version jouable en ligne entre amis**. Les
étapes 7 et 8 viennent après les premiers retours des joueurs.
