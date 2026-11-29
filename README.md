<div align="center">

# Offday

**Une boutique de sweats où la collection pend sur un fil.**
On touche une pièce, elle pivote. On la touche encore, la fiche produit s'ouvre et on la teint d'un geste.

[![Démo en ligne](https://img.shields.io/badge/Démo-offday--flutter.vercel.app-1B1A18?style=for-the-badge&logo=vercel)](https://offday-flutter.vercel.app)
![Flutter](https://img.shields.io/badge/Flutter-3.38-02569B?logo=flutter)
![Web · Android · iOS](https://img.shields.io/badge/Web%20·%20Android%20·%20iOS-F5F0E9)
[![APK Android](https://img.shields.io/badge/Android-APK-1B1A18?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Donchaminade/offday/releases/latest)
![Licence MIT](https://img.shields.io/badge/licence-MIT-B59A6A)

<img src="screenshots/demo.gif" alt="Démo animée" width="300"/>

</div>

> Concept indépendant, non officiel. Recréation en Flutter du concept « New age shopping concept » de **Zain Mehmood ([@zain_dev_](https://www.instagram.com/zain_dev_/))** : https://www.instagram.com/reel/DgMj4A2O1BL/ . Offday n'est pas une vraie marque, rien n'est vendu.

## ⭐ Star & Fork

Si ce projet t'inspire ou t'aide, **laisse une ⭐ sur le dépôt** et **forke-le** pour l'adapter à ta propre boutique. Ça aide énormément à le faire connaître.

## Aperçu

| Le portant | Premier toucher : elle pivote | Regarder de plus près | Fiche produit |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/01-portant.png" width="200"/> | <img src="screenshots/02-piece-retournee.png" width="200"/> | <img src="screenshots/03-regarder-de-plus-pres.png" width="200"/> | <img src="screenshots/04-fiche-produit.png" width="200"/> |
| **Teinture en vague (Cobalt)** | **Vue de dos (Tangerine, XL)** | **Adding...** | **Added to bag** |
| <img src="screenshots/05-teinture-cobalt.png" width="200"/> | <img src="screenshots/06-dos.png" width="200"/> | <img src="screenshots/07-adding.png" width="200"/> | <img src="screenshots/08-added-to-bag.png" width="200"/> |
| **Panier** | **Recherche** | **Petit écran 390 × 664** | |
| <img src="screenshots/09-panier.png" width="200"/> | <img src="screenshots/10-recherche.png" width="200"/> | <img src="screenshots/11-fiche-390x664.png" width="200"/> | |

Captures en 390 × 844 (@2x). Vidéos de démo : [`video/offday-1920x1080.mp4`](video/offday-1920x1080.mp4) (16:9) et [`video/offday-1080x1920.mp4`](video/offday-1080x1920.mp4) (9:16).

## Le parcours

1. **Le portant** : dix sweats heavyweight pendent de profil sur un fil, chacun sur son cintre en bois avec une étiquette kraft « OFFDAY $89 ». On fait glisser le fil, et les cintres se balancent selon la vitesse du geste.
2. **Premier toucher, la pièce pivote** : le sweat se balance, tourne de face (logo Flutter sur la poitrine) et grandit un peu. Les voisins s'écartent et le nom et le prix apparaissent en bas à gauche.
3. **Second toucher, on regarde de plus près** : le sweat quitte le portant et devient la fiche produit (élément partagé). Le portant reste visible en transparence pendant que la fiche monte.
4. **Teinture en vague** : quatre pastilles (Original, Cobalt, Tangerine, Pink). La couleur monte de l'ourlet vers la capuche avec une vague légèrement en diagonale, cordons compris.
5. **Tourner le vêtement** : on glisse sur le sweat pour passer de face à dos, en passant par le profil.
6. **Tailles** : S, M, L, XL, avec une pastille noire qui glisse. Les mesures suivent la taille (M : poitrine 57 cm, longueur 70 cm).
7. **Add to bag** : le bouton passe en gris « Adding... », puis « Added to bag », et la pastille du sac s'anime.

## Ce qui marche (maquette, sans backend)

| Où | Action | Résultat |
|---|---|---|
| Portant | glisser | défilement avec inertie, bords élastiques, balancement des cintres |
| Portant | toucher une pièce | elle pivote de face ; un second toucher ouvre la fiche |
| Portant | « Shop the collection → » | ouvre la fiche de la pièce choisie ou de celle au centre |
| En-tête | recherche | liste filtrable des 10 pièces, ouvre la fiche |
| En-tête | compte | commandes, favoris, guide des tailles, livraison et retours |
| En-tête / fiche | sac | lignes, quantités +/−, sous-total, « Checkout » simulé |
| Fiche | pastilles | teinture en vague (fondu si « réduire les animations ») |
| Fiche | glisser ou toucher le sweat | face ↔ dos |
| Fiche | S M L XL | mesures mises à jour |
| Fiche | Add to bag | Adding... → Added to bag, compteur du sac |

`?demo=1` joue tout le parcours automatiquement : https://offday-flutter.vercel.app/?demo=1

## Comment c'est fait

- **Flutter 3.38**, une seule base de code pour le web, Android et iOS. Aucune dépendance en dehors du SDK (et `web`).
- **Trois photos seulement** (face, profil, dos) d'un sweat gris chiné, détourées. Les dix coloris et les teintures sont calculés en direct avec `ColorFilter.matrix`. Le cintre et les cordons sont des calques séparés, donc le bois ne change pas de couleur.
- **Teinture** : `ClipPath` avec un `CustomClipper` en vague au-dessus de l'ancienne couleur, et un `ShaderMask` pour la ligne « mouillée ».
- **Rotation** : images clés profil, face, profil inversé, dos, avec fondu, compression horizontale et un léger flou de mouvement.
- **Portant** : une mise en page faite main (Stack + Ticker). Chaque cintre est un pendule amorti.
- **Fiche** : route transparente et `Hero` sur le sweat. L'étiquette disparaît pendant le vol.
- Typo : Instrument Serif et Inter. `prefers-reduced-motion` est respecté.

```
lib/
  main.dart      app, démo ?demo=1
  rack.dart      portant, fil, pendules, rotation
  product.dart   fiche produit, teinture, tailles, panier
  hoodie.dart    rendu du sweat (calques, teinte, vague, impression)
  sheets.dart    recherche, compte, sac
  data.dart      pièces, teintes, tailles, panier
assets/img/      calques du sweat (webp)
assets_src/      photos sources et script de détourage
```

## Installer sur Android

L'APK est dans la [dernière Release](https://github.com/Donchaminade/offday/releases/latest) (`Offday-v1.0.0.apk`). Sur le téléphone, autorise l'installation depuis cette source, puis ouvre le fichier.

## Lancer le projet

```bash
flutter pub get
flutter run -d chrome          # web
flutter run                    # Android / iOS
flutter build web --release    # build/web
```

Le déploiement Vercel installe Flutter via `tool/vercel-install.sh` puis lance `flutter build web` (voir `vercel.json`). Chaque push sur `main` redéploie.

## Crédits

- Concept, design et animation d'origine : **Zain Mehmood – [@zain_dev_](https://www.instagram.com/zain_dev_/)**, reel « New age shopping concept » : https://www.instagram.com/reel/DgMj4A2O1BL/
- Recréation Flutter : **[Donchaminade](https://github.com/Donchaminade)**, Lomé.
- Photos des sweats générées puis détourées pour ce projet. Polices Instrument Serif et Inter (SIL OFL). Le logo Flutter est une marque de Google.
- La face arrière de l'original montrait le portrait de l'auteur : il est remplacé ici par un simple écusson Offday.

Concept indépendant, non officiel. Projet sous licence MIT.

---

<div align="center">

**⭐ Star & Fork** si tu as aimé ! Les retours et les PR sont les bienvenus.

</div>
