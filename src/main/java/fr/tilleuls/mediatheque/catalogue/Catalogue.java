package fr.tilleuls.mediatheque.catalogue;

import fr.tilleuls.mediatheque.model.Document;

import java.text.Normalizer;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Le catalogue des documents de la médiathèque.
 */
public class Catalogue {

    private final Map<String, Document> documentsParCode = new ConcurrentHashMap<>();
    private final List<Document> documents = new ArrayList<>();
    private final Map<Document, String> titresNormalises = new ConcurrentHashMap<>();
    private final Map<String, List<Document>> indexTrigrammes = new ConcurrentHashMap<>();
    private final Map<String, List<Document>> cacheRecherches = new ConcurrentHashMap<>();

    public synchronized void ajouter(Document document) {
        documents.add(document);
        documentsParCode.put(document.code(), document);

        String titreNormalise = sansAccents(document.titre());
        titresNormalises.put(document, titreNormalise);

        for (int i = 0; i <= titreNormalise.length() - 3; i++) {
            String trigramme = titreNormalise.substring(i, i + 3);
            indexTrigrammes.computeIfAbsent(trigramme,
                    cle -> java.util.Collections.synchronizedList(new ArrayList<>()))
                    .add(document);
        }
        cacheRecherches.clear();
    }

    public Optional<Document> parCode(String code) {
        return Optional.ofNullable(documentsParCode.get(code));
    }

    /**
     * Recherche par titre, sans tenir compte des majuscules ni des accents.
     *
     * @return au plus {@code maximum} documents, dans l'ordre du catalogue
     */
    public List<Document> rechercherParTitre(String texte, int maximum) {
        if (maximum <= 0) {
            return List.of();
        }

        String recherche = sansAccents(texte);
        String cleCache = recherche + '\u001f' + maximum;
        List<Document> cache = cacheRecherches.get(cleCache);
        if (cache != null) {
            return cache;
        }

        List<Document> candidats;
        if (recherche.length() < 3) {
            candidats = documents;
        } else {
            String plusPetitTrigramme = null;
            int plusPetitNombre = Integer.MAX_VALUE;

            for (int i = 0; i <= recherche.length() - 3; i++) {
                String trigramme = recherche.substring(i, i + 3);
                List<Document> liste = indexTrigrammes.get(trigramme);
                if (liste == null || liste.isEmpty()) {
                    candidats = List.of();
                    cacheRecherches.put(cleCache, candidats);
                    return candidats;
                }
                if (liste.size() < plusPetitNombre) {
                    plusPetitNombre = liste.size();
                    plusPetitTrigramme = trigramme;
                }
            }
            candidats = indexTrigrammes.get(plusPetitTrigramme);
        }

        List<Document> resultats = new ArrayList<>(Math.min(maximum, candidats.size()));
        synchronized (this) {
            for (Document document : candidats) {
                String titre = titresNormalises.get(document);
                if (titre != null && titre.contains(recherche)) {
                    resultats.add(document);
                    if (resultats.size() == maximum) {
                        break;
                    }
                }
            }
        }

        List<Document> resultatImmuable = List.copyOf(resultats);
        cacheRecherches.put(cleCache, resultatImmuable);
        return resultatImmuable;
    }

    public int taille() {
        return documents.size();
    }

    static String sansAccents(String texte) {
        return Normalizer.normalize(texte, Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "")
                .toLowerCase(Locale.ROOT);
    }
}
