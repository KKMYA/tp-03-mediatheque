# Recherche nominale
GET {{base}}/api/documents?titre=Petit
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" == "L-00002"
jsonpath "$[0].titre" == "Le Petit Prince"
jsonpath "$[0].type" == "LIVRE"

# Recherche avec titre trop court
GET {{base}}/api/documents?titre=Le
HTTP 400
[Asserts]
jsonpath "$.erreur" exists

# Document existant
GET {{base}}/api/documents/L-00001
HTTP 200
[Asserts]
jsonpath "$.code" == "L-00001"
jsonpath "$.titre" == "Les Misérables"
jsonpath "$.disponible" == false

# Document inconnu
GET {{base}}/api/documents/X-99999
HTTP 404
[Asserts]
jsonpath "$.erreur" exists
