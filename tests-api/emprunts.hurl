# Emprunt nominal avec valeur réutilisée dans la suite
POST {{base}}/api/emprunts
{
  "adherent": "A-0002",
  "document": "L-00002"
}
HTTP 201
[Captures]
document_emprunte: jsonpath "$['document']"
[Asserts]
jsonpath "$.adherent" == "A-0002"
jsonpath "$.document" == "L-00002"
jsonpath "$.dateEmprunt" exists
jsonpath "$.dateRetourPrevue" exists

# Vérifier que la valeur capturée reflète l'emprunt
GET {{base}}/api/documents/{{document_emprunte}}
HTTP 200
[Asserts]
jsonpath "$.code" == "L-00002"
jsonpath "$.disponible" == false

# Corps JSON invalide
POST {{base}}/api/emprunts
{}
HTTP 400
[Asserts]
jsonpath "$.erreur" exists

# Adhérent inconnu
POST {{base}}/api/emprunts
{
  "adherent": "X-99999",
  "document": "L-00002"
}
HTTP 404
[Asserts]
jsonpath "$.erreur" exists

# Document inconnu
POST {{base}}/api/emprunts
{
  "adherent": "A-0002",
  "document": "X-99999"
}
HTTP 404
[Asserts]
jsonpath "$.erreur" exists

# Document déjà emprunté
POST {{base}}/api/emprunts
{
  "adherent": "A-0003",
  "document": "L-00001"
}
HTTP 409
[Asserts]
jsonpath "$.erreur" exists
