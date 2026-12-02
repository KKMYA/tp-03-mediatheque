# Notes MED-302

## Écart corrigé

- `POST /api/reservations` renvoyait `200` lors d'un refus métier (`ReservationRefuseeException`).
- Le contrat `docs/API.md` exige `409 Conflict` pour une réservation refusée.
- Correction dans `src/main/java/fr/tilleuls/mediatheque/api/ServeurApi.java` : le statut HTTP est passé à `409`.

## Tests ajoutés

- `health.hurl` : santé de l'API et documents connus.
- `documents.hurl` : recherche nominale, recherche trop courte (`400`), document connu, document inconnu (`404`).
- `emprunts.hurl` : emprunt nominal, corps invalide (`400`), adhérent inconnu (`404`), document inconnu (`404`), document déjà emprunté (`409`) et réutilisation d'une valeur capturée.
- `reservations.hurl` : réservation nominale, refus métier (`409`), adhérent inconnu (`404`), document inconnu (`404`) et adhérent sans réservations (`404`).
