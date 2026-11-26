# Spec du moteur — Règles du Giretra

> Version : **v2.2** (sens de jeu anti-horaire)
> **Source de vérité : le code du moteur de référence** [`giretra/giretra`](https://github.com/giretra/giretra)
> (`src/Giretra.Core`, commit `61119b7`, licence Apache-2.0). Quand sa doc (`docs/RULES.md`) contredit son code,
> **c'est le code qui fait foi**. Les écarts sont listés dans [decisions.md](decisions.md).
> Nous ne copions pas ce code : nous réécrivons le moteur en Dart, en TDD, à partir de cette spec.

## Conventions

- **Places** (sens inverse des aiguilles d'une montre) : `Sud → Est → Nord → Ouest → Sud…`
- **Équipes** : `NS` (Nord + Sud) et `EO` (Ouest + Est). Les coéquipiers sont face à face.
- **« À droite de X »** = le joueur suivant X dans le sens inverse des aiguilles d'une montre.
- **Enseignes** : `♣ Trèfle`, `♦ Carreau`, `♥ Cœur`, `♠ Pique`. **Rangs** : `A, R, D, V, 10, 9, 8, 7`.
- **Points de carte** : points comptés dans les plis pendant une donne.
- **Points de partie** : points ajoutés au score de la partie à la fin d'une donne.
- **Annonceur** : l'équipe dont l'enchère est jouée. **Défense** : l'autre équipe.

---

## 1. Matériel et joueurs — `R-SETUP`

| ID | Règle |
|---|---|
| R-SETUP-01 | 4 joueurs, 2 équipes de 2 (NS contre EO). |
| R-SETUP-02 | 32 cartes : 4 enseignes × 8 rangs, chaque carte est unique. |
| R-SETUP-03 | Le jeu tourne dans le sens inverse des aiguilles d'une montre (distribution, enchères, plis). |

## 2. Paquet, coupe et distribution — `R-DEAL`

| ID | Règle |
|---|---|
| R-DEAL-01 | Le paquet est mélangé **une seule fois**, avant la toute première donne de la table. Ensuite, il n'est **jamais** mélangé, ni entre les donnes ni entre les parties. |
| R-DEAL-02 | Avant chaque donne, le joueur **à droite du donneur** coupe. |
| R-DEAL-03 | La coupe prend **de 6 à 26 cartes**, comptées **depuis le dessus ou depuis le dessous**, au choix du joueur. |
| R-DEAL-04 | On sépare le paquet au point de coupe, puis la partie du bas passe au-dessus. |
| R-DEAL-05 | Première distribution : en partant du joueur à droite du donneur, en sens inverse des aiguilles d'une montre, **3 cartes** à chacun, puis **2 cartes** à chacun. Chaque joueur a 5 cartes, il en reste 12. |
| R-DEAL-06 | Après la négociation, **3 cartes** d'un coup à chacun, dans le même ordre. Chaque joueur a 8 cartes. |
| R-DEAL-07 | Les cartes sont distribuées depuis le dessus du paquet. |
| R-DEAL-08 | Le premier donneur est tiré au hasard. Ensuite, le donneur tourne en sens inverse des aiguilles d'une montre. |
| R-DEAL-09 | **Ramassage** : à la fin de la donne, le paquet est reformé avec **les plis de l'équipe du donneur au-dessus**, puis ceux de l'autre équipe. Dans chaque tas, les plis sont dans l'ordre où ils ont été gagnés, et les cartes d'un pli dans l'ordre où elles ont été jouées. |

**EX-DEAL-01** — Paquet `c1…c32` (c1 au-dessus). Coupe de 10 cartes **depuis le dessus** → `c11…c32, c1…c10`.

**EX-DEAL-02** — Paquet `c1…c32`. Coupe de 10 cartes **depuis le dessous** (point de coupe après `c22`) → `c23…c32, c1…c22`.

**EX-DEAL-03** — Une coupe de 5 ou de 27 cartes est **refusée**.

**EX-DEAL-04** — Donneur Ouest. Après la coupe, paquet `p1…p32`. Première distribution : Sud `p1-p3, p13-p14` ;
Est `p4-p6, p15-p16` ; Nord `p7-p9, p17-p18` ; Ouest `p10-p12, p19-p20`.
Seconde distribution : Sud `p21-p23` ; Est `p24-p26` ; Nord `p27-p29` ; Ouest `p30-p32`.

**EX-DEAL-05** — Donneur Ouest (équipe EO). EO a gagné les plis 2, 3, 5, 6, 7 ; NS les plis 1, 4, 8.
→ Nouveau paquet, du dessus vers le dessous : pli 2, pli 3, pli 5, pli 6, pli 7, pli 1, pli 4, pli 8
(les 4 cartes de chaque pli dans l'ordre où elles ont été jouées).

## 3. Modes de jeu — `R-MODE`

| ID | Règle |
|---|---|
| R-MODE-01 | 6 modes : `Trèfle`, `Carreau`, `Cœur`, `Pique` (modes **Couleur**), `Sans Atout` et `Tout Atout`. |
| R-MODE-02 | Hiérarchie, du plus bas au plus haut : **Trèfle < Carreau < Cœur < Pique < Sans Atout < Tout Atout**. |
| R-MODE-03 | En Couleur, une enseigne est atout. En Sans Atout, il n'y a aucun atout. En Tout Atout, toutes les enseignes utilisent l'ordre et les valeurs « atout », mais **aucune enseigne ne coupe une autre**. |

## 4. Ordre et valeur des cartes — `R-CARD`

| ID | Règle |
|---|---|
| R-CARD-01 | Ordre **atout** (atout en Couleur, toutes les enseignes en Tout Atout) : **V > 9 > A > 10 > R > D > 8 > 7**. |
| R-CARD-02 | Ordre **normal** (non-atout en Couleur, toutes les enseignes en Sans Atout) : **A > 10 > R > D > V > 9 > 8 > 7**. |
| R-CARD-03 | Valeur **atout** : V=20, 9=14, A=11, 10=10, R=4, D=3, 8=0, 7=0 (62 par enseigne). |
| R-CARD-04 | Valeur **normale** : A=11, 10=10, R=4, D=3, V=2, 9=0, 8=0, 7=0 (30 par enseigne). |
| R-CARD-05 | **Dix de der** : +10 points de carte pour l'équipe qui gagne le 8e pli. |
| R-CARD-06 | Total des points de carte d'une donne : Couleur **162**, Sans Atout **130**, Tout Atout **258**. |

**EX-CARD-01** — Tout Atout : `4 × 62 + 10 = 258`. **EX-CARD-02** — Cœur : `62 + 3 × 30 + 10 = 162`.
**EX-CARD-03** — Sans Atout : `4 × 30 + 10 = 130`.

## 5. Négociation (enchères) — `R-BID`

Actions possibles : **Annoncer** un mode, **Bonne** (accepter), **Contré**, **Surcontré**.
On ne peut jamais « passer » sans rien dire : dire « Bonne » est la façon d'accepter.

| ID | Règle |
|---|---|
| R-BID-01 | La négociation a lieu après la première distribution (5 cartes en main). |
| R-BID-02 | Le joueur à droite du donneur parle en premier et **doit annoncer** un mode. |
| R-BID-03 | Ensuite, on parle à tour de rôle en sens inverse des aiguilles d'une montre. |
| R-BID-04 | **Annoncer** : le mode doit être **strictement supérieur** à l'enchère en cours. |
| R-BID-05 | Chaque équipe ne peut faire **qu'une seule annonce Couleur** par donne (elle peut ensuite annoncer Sans Atout ou Tout Atout). |
| R-BID-06 | Un joueur qui a dit **Bonne** ne peut plus **annoncer** tant qu'il n'y a pas eu de nouvelle annonce. Chaque nouvelle annonce rend la parole d'annonce à tout le monde (sous réserve des autres règles). |
| R-BID-07 | **Après un Contré**, plus personne ne peut annoncer. |
| R-BID-08 | **Verrou Trèfle / Sans Atout** : si l'enchère en cours est Trèfle ou Sans Atout et qu'un **adversaire** de l'annonceur dit Bonne, plus personne ne peut annoncer. Le multiplicateur ne change pas (×1). |
| R-BID-09 | **Contré** : on peut contrer une enchère **adverse** pas encore contrée. Ce n'est pas forcément l'enchère en cours, ça peut être une enchère plus ancienne, avec deux limites : (a) si le joueur a déjà parlé (annonce ou Bonne), il ne peut contrer que les enchères faites **après sa première prise de parole** ; (b) si une enchère est déjà contrée, on ne peut plus contrer une enchère annoncée **après** elle. |
| R-BID-10 | **Surcontré** : seule l'**équipe de l'annonceur** de l'enchère contrée peut surcontrer, et seulement l'enchère contrée **prioritaire** (R-BID-12). Impossible en **Sans Atout**. Un mode ne peut être surcontré qu'une fois. |
| R-BID-11 | **Fin** : la négociation se termine après **3 Bonne consécutives**. Une annonce, un Contré ou un Surcontré remet le compteur à zéro. |
| R-BID-12 | **Enchère jouée** : si au moins une enchère a été contrée, on joue la **première enchère contrée dans l'ordre des annonces**, à ×2 (×4 si elle a été surcontrée). Sinon, on joue la dernière (plus haute) enchère, à ×1. L'annonceur est l'équipe qui a annoncé ce mode. |

Dans les exemples : donneur Ouest, donc Sud parle en premier.

**EX-BID-01** — Sud « Cœur », Est, Nord et Ouest : Bonne → **Cœur ×1**, annonceur **NS**.

**EX-BID-02** — Sud « Trèfle », Est « Pique », Nord, Ouest et Sud : Bonne → **Pique ×1**, annonceur **EO**.

**EX-BID-03** — Sud « Carreau », Est Bonne, Nord veut annoncer « Pique » → **refusé** (R-BID-05). Nord peut annoncer Sans Atout ou Tout Atout.

**EX-BID-04** — Sud « Cœur », Est veut annoncer « Carreau » → **refusé** (R-BID-04).

**EX-BID-05** — Sud veut dire Bonne → **refusé** (R-BID-02).

**EX-BID-06** — Sud « Pique », Est Contré, Nord, Ouest et Sud : Bonne → **Pique ×2**, annonceur **NS**.

**EX-BID-07** (exemple 4 de la référence) — Sud « Pique », Est Contré, Nord Bonne, Ouest Bonne, Sud Surcontré,
Est, Nord et Ouest : Bonne → **Pique ×4**, annonceur **NS**.

**EX-BID-08** — Sud « Sans Atout », Est Contré, Nord veut surcontrer → **refusé** (R-BID-10).

**EX-BID-09** — Sud « Cœur », Est Contré, Nord veut annoncer « Tout Atout » → **refusé** (R-BID-07).

**EX-BID-10** — Sud « Cœur », Est Bonne, Nord veut contrer → **refusé** (R-BID-09) : on ne contre pas son partenaire.

**EX-BID-11** — Sud « Trèfle », Est Bonne (verrou R-BID-08), Nord veut annoncer « Tout Atout » → **refusé**.
Nord Bonne, Ouest Bonne → **Trèfle ×1**, annonceur **NS** (rappel : Trèfle vaut 32 de base, R-SCORE-02).

**EX-BID-12** — Sud « Trèfle », Est Bonne, Nord Bonne, Ouest Contré, Sud Surcontré, puis 3 Bonne → **Trèfle ×4**, annonceur **NS**.

**EX-BID-13** — Sud « Trèfle », Est « Cœur », Nord Bonne → pas de verrou (l'enchère en cours est Cœur) : Ouest peut encore annoncer.

**EX-BID-14** (exemple 3 de la référence) — Sud « Trèfle », Est « Cœur », Nord Contré (sur Cœur), Ouest Contré (sur Trèfle), puis 3 Bonne
→ **Trèfle ×2**, annonceur **NS** : Trèfle a été annoncé avant Cœur, il est prioritaire (R-BID-12).

**EX-BID-15** — Sud « Trèfle », Est « Cœur », Nord Contré (sur Cœur). Ouest veut contrer Trèfle → **autorisé** :
Trèfle a été annoncé avant Cœur (R-BID-09 b). Trèfle devient l'enchère prioritaire.

**EX-BID-16** — Suite d'EX-BID-14 (Trèfle et Cœur contrés, c'est à Sud). Sud surcontre Trèfle → **autorisé**.
Est veut alors surcontrer Cœur → **refusé** : seule l'enchère prioritaire (Trèfle) peut être surcontrée.
Est, Nord et Ouest : Bonne → **Trèfle ×4**, annonceur NS.

**EX-BID-17** — Sud « Carreau », Est Bonne, Nord « Sans Atout », Ouest Bonne (verrou R-BID-08), Sud Bonne.
C'est à Est. Il veut contrer Carreau → **refusé** : il a déjà parlé après Carreau (R-BID-09 a).
Est peut en revanche contrer **Sans Atout** (annoncé après sa première prise de parole).

**EX-BID-18** — Sud « Carreau », Est Bonne, Nord Bonne, Ouest « Cœur », Sud « Sans Atout ». Est veut annoncer
« Tout Atout » → **autorisé** : il avait dit Bonne sur Carreau, mais il y a eu de nouvelles annonces depuis (R-BID-06).

## 6. Jeu des plis — `R-PLAY`

| ID | Règle |
|---|---|
| R-PLAY-01 | 8 plis par donne. Chaque joueur pose une carte par pli, en sens inverse des aiguilles d'une montre. |
| R-PLAY-02 | Le joueur **à droite du donneur** entame le premier pli, quel que soit l'annonceur. On peut entamer n'importe quelle carte. |
| R-PLAY-03 | Le gagnant d'un pli entame le suivant. |
| R-PLAY-04 | **Fournir** : si le joueur a une carte de l'enseigne demandée, il doit en jouer une. |
| R-PLAY-05 | **Monter** : en fournissant, il doit battre la plus forte carte du pli s'il le peut (même celle de son partenaire), **en Tout Atout** et **en Couleur quand l'atout est demandé**. En Sans Atout, et en Couleur quand une enseigne non-atout est demandée, il n'y a pas d'obligation de monter. |
| R-PLAY-06 | **Couper (Couleur)** : s'il ne peut pas fournir et qu'il a de l'atout, il doit jouer atout. |
| R-PLAY-07 | **Exception** : si son **partenaire est maître** du pli avec une carte **non-atout** (et qu'aucun atout n'a été joué), il peut jouer n'importe quelle carte. |
| R-PLAY-08 | **Surcouper (Couleur)** : si un atout a déjà été joué dans le pli, il doit jouer un atout plus fort s'il en a un, **même si c'est son partenaire** qui est maître. |
| R-PLAY-09 | **Sous-couper (Couleur)** : s'il ne peut pas surcouper, il doit quand même jouer un atout (plus faible) s'il en a. |
| R-PLAY-10 | **Défausser** : s'il ne peut pas fournir et n'a pas d'atout (ou en Sans Atout / Tout Atout), il joue n'importe quelle carte. |
| R-PLAY-11 | **Gain du pli** : s'il y a de l'atout (Couleur), le plus fort atout gagne. Sinon, la plus forte carte de l'enseigne demandée gagne, selon l'ordre du mode (R-CARD-01 / 02). |

**EX-PLAY-01** — Cœur atout. Sud entame ♠A. Est n'a pas de ♠, a ♥7 et ♦R → **doit** jouer ♥7.

**EX-PLAY-02** — Cœur atout. Sud ♠A, Est ♠7. Nord n'a pas de ♠, a ♥V et ♦7 → partenaire maître en non-atout : **peut** jouer ♦7.

**EX-PLAY-03** — Cœur atout. Sud ♠7, Est coupe ♥9. Nord n'a pas de ♠, a ♥V et ♥8 → **doit** jouer ♥V.

**EX-PLAY-04** — Cœur atout. Sud ♠7, Est ♠A, Nord coupe ♥10. Ouest n'a pas de ♠, a ♥9 et ♣A → **doit** jouer ♥9.

**EX-PLAY-05** — Cœur atout. Sud ♠7, Est coupe ♥V. Nord n'a pas de ♠, a ♥8 et ♦A → **doit** jouer ♥8 (sous-coupe).

**EX-PLAY-06** — Cœur atout. Sud ♠A, Est coupe ♥8, Nord (ni ♠ ni ♥) défausse ♦7. Ouest (partenaire d'Est) n'a pas de ♠, a ♥V et ♣7
→ **doit** jouer ♥V (surcoupe sur son partenaire).

**EX-PLAY-07** — Cœur atout. Sud entame ♥10. Est a ♥A, ♥7 → **doit** jouer ♥A (monter à l'atout : A > 10).

**EX-PLAY-08** — Cœur atout. Sud entame ♠10. Est a ♠A et ♠7 → **peut** jouer l'un ou l'autre.

**EX-PLAY-09** — Tout Atout. Sud ♣A. Est a ♣V, ♣7 et ♦A → **doit** jouer ♣V.

**EX-PLAY-10** — Tout Atout. Sud ♣V. Est a ♣9 et ♣7 → ne peut pas monter : ♣9 ou ♣7 au choix.

**EX-PLAY-11** — Sans Atout. Sud ♠10. Est a ♠7 et ♠A → ♠7 ou ♠A au choix.

**EX-PLAY-12** — Pique atout. Pli : Sud ♦10, Est ♦A, Nord ♠7, Ouest ♦R → **Nord** gagne.

**EX-PLAY-13** — Sans Atout. Pli : Sud ♦9, Est ♠A, Nord ♦V, Ouest ♦7 → **Nord** gagne.

**EX-PLAY-14** — Tout Atout. Pli : Sud ♥A, Est ♥9, Nord ♣V, Ouest ♥R → **Est** gagne.

## 7. Décompte d'une donne — `R-SCORE`

| ID | Règle |
|---|---|
| R-SCORE-01 | À la fin des 8 plis, chaque équipe compte ses points de carte, dix de der compris. |
| R-SCORE-02 | **Points de base** : Trèfle **32**, Carreau / Cœur / Pique **16**, Sans Atout **52**, Tout Atout **26**. |
| R-SCORE-03 | **Multiplicateur** : ×1 normal, ×2 contré, ×4 surcontré. Il s'applique à tous les points de partie de la donne, capot compris. |
| R-SCORE-04 | **Égalité** : si les deux équipes ont exactement les mêmes points de carte, personne ne marque (81-81, 65-65, 129-129). |
| R-SCORE-05 | **Couleur** : l'annonceur gagne s'il a **au moins 82**. Le gagnant marque la base (32 ou 16) × multiplicateur, le perdant 0. |
| R-SCORE-06 | **Sans Atout** : l'annonceur gagne s'il a **au moins 65** (65-65 est une égalité, R-SCORE-04). Le gagnant marque 52 × multiplicateur. |
| R-SCORE-07 | **Tout Atout contré ou surcontré** : pas de partage. Si l'annonceur a au moins 129 (hors égalité), il marque 26 × multiplicateur. Sinon, la défense marque 26 × multiplicateur. |
| R-SCORE-08 | **Tout Atout ×1, échec** : si l'annonceur a **moins de 129**, il marque 0 et la défense marque 26. |
| R-SCORE-09 | **Tout Atout ×1, partage** : sinon, chaque équipe divise ses points de carte par 10 et **arrondit au plus proche** (5 arrondi vers le haut). Puis, dans l'ordre : (a) si les deux arrondis sont égaux, c'est 0-0 ; (b) si la défense a moins de 6, l'annonceur marque 26 et la défense 0 ; (c) sinon, l'annonceur marque au plus 20, la défense au moins 6, et si le total dépasse 26, la défense marque 26 moins les points de l'annonceur. |
| R-SCORE-10 | Les points de partie sont ajoutés au score de chaque équipe. |

**EX-SCORE-01** — Cœur, annonceur NS : NS 90, EO 72 → **NS +16**.
**EX-SCORE-02** — Cœur, annonceur NS : NS 80, EO 82 → **EO +16**.
**EX-SCORE-03** — Cœur : 81-81 → **0-0**.
**EX-SCORE-04** — Cœur contré, annonceur NS : NS 100, EO 62 → **NS +32**.
**EX-SCORE-05** — Pique surcontré, annonceur NS : NS 70, EO 92 → **EO +64**.
**EX-SCORE-06** — Trèfle ×1, annonceur NS : NS 100, EO 62 → **NS +32**.
**EX-SCORE-07** — Trèfle contré, annonceur NS : NS 70, EO 92 → **EO +64**.
**EX-SCORE-08** — Sans Atout, annonceur EO : EO 80, NS 50 → **EO +52**.
**EX-SCORE-09** — Sans Atout : 65-65 → **0-0**.
**EX-SCORE-10** — Sans Atout contré, annonceur NS : NS 64, EO 66 → **EO +104**.

Tout Atout ×1, annonceur NS (exemples de la référence + cas limites) :

| NS (annonceur) | EO (défense) | Arrondis | Résultat |
|---|---|---|---|
| 199 | 59 | 20 / 6 | **NS +20, EO +6** |
| 150 | 108 | 15 / 11 | **NS +15, EO +11** |
| 145 | 113 | 15 / 11 | **NS +15, EO +11** |
| 134 | 124 | 13 / 12 | **NS +13, EO +12** (total 25) |
| 132 | 126 | 13 / 13 | **0-0** |
| 131 | 127 | 13 / 13 | **0-0** |
| 129 | 129 | — | **0-0** |
| 205 | 53 | 21 / 5 | **NS +26, EO +0** (défense < 6) |
| 120 | 138 | — | **NS +0, EO +26** |

**EX-SCORE-11** — Tout Atout contré, annonceur NS : NS 150, EO 108 → **NS +52, EO +0**.
**EX-SCORE-12** — Tout Atout surcontré, annonceur NS : NS 120, EO 138 → **EO +104**.

## 8. Capot — `R-CAPOT`

| ID | Règle |
|---|---|
| R-CAPOT-01 | Une équipe fait **capot** quand elle remporte les 8 plis, qu'elle soit annonceur ou défense. Le capot remplace le décompte normal. |
| R-CAPOT-02 | Capot en **Tout Atout** : **35** si c'est l'annonceur, **45** si c'est la défense. |
| R-CAPOT-03 | Capot en **Sans Atout** : **90**. |
| R-CAPOT-04 | Capot en **Couleur** : **victoire immédiate de la partie** pour l'équipe qui a fait capot, quel que soit le score. |
| R-CAPOT-05 | Les capots Tout Atout et Sans Atout sont multipliés par ×2 / ×4. |

**EX-CAPOT-01** — Tout Atout, annonceur NS, NS fait capot → **NS +35**.
**EX-CAPOT-02** — Tout Atout, annonceur NS, EO fait capot → **EO +45**.
**EX-CAPOT-03** — Sans Atout contré, l'annonceur fait capot → **+180**.
**EX-CAPOT-04** — Cœur, la défense fait capot → la défense **gagne la partie**.

## 9. Fin de partie — `R-GAME`

| ID | Règle |
|---|---|
| R-GAME-01 | L'objectif est de **150** points de partie. |
| R-GAME-02 | Après chaque donne : si **une seule** équipe a atteint l'objectif (≥) et qu'elle a plus de points que l'autre, elle gagne. |
| R-GAME-03 | Si **les deux** équipes ont atteint l'objectif, l'objectif augmente de 100 (250, puis 350…) et la partie continue. |
| R-GAME-04 | Un capot Couleur termine la partie immédiatement (R-CAPOT-04). |

**EX-GAME-01** — 140-100, NS +16 → 156-100 → **NS gagne**.
**EX-GAME-02** — 140-145, Tout Atout NS +15 / EO +11 → 155-156 → **objectif 250**, on continue.
**EX-GAME-03** — 150-150 après une donne → **objectif 250**, on continue.

## 10. Hors périmètre

Il n'y a pas de belote-rebelote, pas d'annonces (tierce, cinquante, cent, carré), et pas de points mis en réserve (« dedans » / litige).
