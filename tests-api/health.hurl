GET {{base}}/health
HTTP 200
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$.status" == "UP"

GET {{base}}/api/documents?titre=Petit
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].code" == "L-00002"

GET {{base}}/api/documents/L-ERROR404
HTTP 404
[Asserts]
jsonpath "$.erreur" exists

GET {{base}}/api/documents/L-00002
HTTP 200
[Asserts]
jsonpath "$.code" == "L-00002"
jsonpath "$.titre" == "Le Petit Prince"