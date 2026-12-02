# Réservation nominale
POST {{base}}/api/reservations
{
  "adherent": "A-0002",
  "document": "L-00001"
}
HTTP 201
[Captures]
document_reserve: jsonpath "$['document']"
[Asserts]
jsonpath "$.adherent" == "A-0002"
jsonpath "$.document" == "L-00001"
jsonpath "$.statut" == "EN_ATTENTE"
jsonpath "$.dateReservation" exists

# Réutiliser la valeur capturée
GET {{base}}/api/adherents/A-0002/reservations
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].document" contains {{document_reserve}}

# Document déjà réservé par cet adhérent : réservation refusée
POST {{base}}/api/reservations
{
  "adherent": "A-0002",
  "document": "L-00001"
}
HTTP 409
[Asserts]
jsonpath "$.erreur" exists

# Adhérent inconnu
POST {{base}}/api/reservations
{
  "adherent": "X-99999",
  "document": "L-00001"
}
HTTP 404
[Asserts]
jsonpath "$.erreur" exists

# Document inconnu
POST {{base}}/api/reservations
{
  "adherent": "A-0002",
  "document": "X-99999"
}
HTTP 404
[Asserts]
jsonpath "$.erreur" exists

# Réservations d'un adhérent inconnu
GET {{base}}/api/adherents/X-99999/reservations
HTTP 404
[Asserts]
jsonpath "$.erreur" exists

# Document déjà réservé par cet adhérent : réservation refusée
POST {{base}}/api/reservations
{
  "adherent": "A-0002",
  "document": "L-00001"
}
HTTP 409
[Asserts]
jsonpath "$.erreur" exists
